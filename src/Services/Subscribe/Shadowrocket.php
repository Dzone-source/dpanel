<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Models\Config;
use App\Services\Subscribe;
use App\Utils\Tools;
use function base64_encode;
use function rawurlencode;
use const PHP_EOL;

/**
 * Shadowrocket (iOS) subscription: a base64 list of standard share links,
 * same transport convention Shadowrocket's own "Subscribe" feature expects
 * (ss:// / vmess:// / vless:// / trojan:// / hysteria2:// / tuic://).
 *
 * Composed from the existing per-protocol builders (Trojan/V2Ray already cover
 * sort=14/11 correctly, Uri's vless/hysteria2/tuic builders cover sort=12/13/2)
 * instead of re-deriving node config decoding. AnyTLS (sort=15) is skipped —
 * Shadowrocket has no AnyTLS support.
 */
final class Shadowrocket extends Base
{
    public function getContent($user): string
    {
        $links = (new Trojan())->getContent($user);
        $links .= (new V2Ray())->getContent($user);
        $links .= $this->buildSsLinks($user);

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

    /**
     * ss:// (sort=0) and SS2022 (sort=1), both SIP002-correct (base64 userinfo) —
     * needed because the SS2022 user key is itself a base64 string and breaks
     * unescaped in a bare "method:password@" userinfo segment.
     */
    private function buildSsLinks($user): string
    {
        if (! Config::obtain('enable_ss_sub')) {
            return '';
        }

        $links = '';
        $nodes_raw = Subscribe::getUserNodes($user);

        foreach ($nodes_raw as $node_raw) {
            $cfg = NodeConfig::decode($node_raw->custom_config);

            if ((int) $node_raw->sort === 0) {
                $userinfo = base64_encode($user->method . ':' . $user->passwd);
                $links .= 'ss://' . $userinfo . '@' . $node_raw->server . ':' . $user->port .
                    '#' . rawurlencode((string) $node_raw->name) . PHP_EOL;

                continue;
            }

            if ((int) $node_raw->sort === 1) {
                $method = (string) ($cfg['method'] ?? '2022-blake3-aes-128-gcm');
                $user_pk = Tools::genSs2022UserPk($user->passwd, $method);

                if (! $user_pk) {
                    continue;
                }

                $server_key = (string) ($cfg['server_key'] ?? '');
                $password = $server_key === '' ? $user_pk : $server_key . ':' . $user_pk;
                $port = NodeConfig::port($cfg);

                $userinfo = base64_encode($method . ':' . $password);
                $links .= 'ss://' . $userinfo . '@' . $node_raw->server . ':' . $port .
                    '#' . rawurlencode((string) $node_raw->name) . PHP_EOL;
            }
        }

        return $links;
    }
}
