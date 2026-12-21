<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Models\Config;
use App\Services\Subscribe;
use function base64_encode;
use function json_decode;
use function rawurlencode;
use const PHP_EOL;

/**
 * Legacy ss:// share links (the whole "method:password@server:port" base64'd,
 * as opposed to SIP002's partial encoding). Previously missing the "ss://"
 * scheme itself, so every link this produced was not a valid URI; also only
 * covered sort=0, so an account with only SS2022 (sort=1) nodes — the common
 * case here — got an empty subscription with no indication why.
 */
final class SS extends Base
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
            if ((int) $node_raw->sort === 0) {
                $links .= 'ss://' . base64_encode($user->method . ':' . $user->passwd . '@' . $node_raw->server . ':' . $user->port) .
                    '#' . rawurlencode((string) $node_raw->name) . PHP_EOL;

                continue;
            }

            if ((int) $node_raw->sort === 1) {
                $cfg = json_decode((string) $node_raw->custom_config, true) ?: [];
                $ss2022 = NodeConfig::ss2022($cfg, $user->passwd);

                if ($ss2022 === null) {
                    continue;
                }

                $port = NodeConfig::port($cfg);
                $links .= 'ss://' . base64_encode($ss2022['method'] . ':' . $ss2022['password'] . '@' . $node_raw->server . ':' . $port) .
                    '#' . rawurlencode((string) $node_raw->name) . PHP_EOL;
            }
        }

        return $links;
    }
}
