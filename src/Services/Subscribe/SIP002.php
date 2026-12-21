<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Models\Config;
use App\Services\Subscribe;
use function base64_encode;
use function http_build_query;
use function json_decode;
use function rawurlencode;
use const PHP_EOL;

/**
 * SIP002 ss:// share links (sort=0 classic SS, sort=1 SS2022). The userinfo
 * segment ("method:password") is base64 per the SIP002 spec — required for
 * SS2022, whose user key is itself a base64 string and breaks unescaped in a
 * bare "method:password@" segment, and previously missing here along with the
 * "ss://" scheme itself (both bugs: the old output wasn't a valid URI at all).
 */
final class SIP002 extends Base
{
    public function getContent($user): string
    {
        $links = '';
        //判断是否开启SS订阅
        if (! Config::obtain('enable_ss_sub')) {
            return $links;
        }

        $nodes_raw = Subscribe::getUserNodes($user);

        foreach ($nodes_raw as $node_raw) {
            $cfg = json_decode((string) $node_raw->custom_config, true) ?: [];

            if ((int) $node_raw->sort === 0) {
                $plugin = (string) ($cfg['plugin'] ?? '');
                $plugin_option = (string) ($cfg['plugin_option'] ?? '');
                $query = $plugin !== ''
                    ? '/?' . http_build_query(['plugin' => $plugin . ($plugin_option !== '' ? ';' . $plugin_option : '')])
                    : '';

                $userinfo = base64_encode($user->method . ':' . $user->passwd);
                $links .= 'ss://' . $userinfo . '@' . $node_raw->server . ':' . $user->port .
                    $query . '#' . rawurlencode((string) $node_raw->name) . PHP_EOL;

                continue;
            }

            if ((int) $node_raw->sort === 1) {
                $ss2022 = NodeConfig::ss2022($cfg, $user->passwd);

                if ($ss2022 === null) {
                    continue;
                }

                $port = NodeConfig::port($cfg);
                $userinfo = base64_encode($ss2022['method'] . ':' . $ss2022['password']);
                $links .= 'ss://' . $userinfo . '@' . $node_raw->server . ':' . $port .
                    '#' . rawurlencode((string) $node_raw->name) . PHP_EOL;
            }
        }

        return $links;
    }
}
