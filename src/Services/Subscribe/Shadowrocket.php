<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Services\Subscribe;
use function base64_encode;

/**
 * Shadowrocket (iOS) subscription: a base64 list of standard share links,
 * same transport convention Shadowrocket's own "Subscribe" feature expects
 * (ss:// / vmess:// / vless:// / trojan:// / hysteria2:// / tuic://).
 *
 * Composed from the existing per-protocol builders (Trojan/V2Ray cover
 * sort=14/11, SIP002 covers sort=0/1, Uri's vless/hysteria2/tuic builders
 * cover sort=12/13/2) instead of re-deriving node config decoding. AnyTLS
 * (sort=15) is skipped — Shadowrocket has no AnyTLS support.
 */
final class Shadowrocket extends Base
{
    public function getContent($user): string
    {
        $links = (new Trojan())->getContent($user);
        $links .= (new V2Ray())->getContent($user);
        $links .= (new SIP002())->getContent($user);

        $uri = new Uri();
        $nodes_raw = Subscribe::getUserNodes($user);

        foreach ($nodes_raw as $node_raw) {
            $cfg = NodeConfig::decode($node_raw->custom_config);

            $links .= match ((int) $node_raw->sort) {
                12 => $uri->buildVless($user->uuid, $node_raw->name, $node_raw->server, $cfg),
                13 => $uri->buildHysteria2($user->uuid, $node_raw->name, $node_raw->server, $cfg),
                2 => $uri->buildTuic($user->uuid, $user->passwd, $node_raw->name, $node_raw->server, $cfg),
                default => '',
            };
        }

        if ($links === '') {
            return '';
        }

        return base64_encode($links);
    }
}
