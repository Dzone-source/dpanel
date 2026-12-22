<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Services\Subscribe;
use function base64_encode;
use function http_build_query;
use function rawurlencode;
use const PHP_EOL;
use const PHP_QUERY_RFC3986;

/**
 * Shadowrocket (iOS) subscription: a base64 list of share links.
 *
 * VLESS (sort=11-when-vless, sort=12) uses Shadowrocket's OWN proprietary
 * vless:// dialect, confirmed against Xboard's dedicated
 * app/Protocols/Shadowrocket.php::buildVless() (github.com/cedar2025/Xboard) —
 * NOT the generic Xray-core vless:// share-link format used by v2rayN/NekoBox/
 * Clash (which Uri.php/V2Ray.php correctly produce for those). Shadowrocket's
 * version base64-encodes the whole "auto:uuid@host:port" userinfo, has no
 * "security"/"type"/"flow" keys at all, and instead uses "tls"/"xtls"
 * (0/1/2)/"obfs"/"peer". A standard vless:// link gets *accepted* by
 * Shadowrocket without a parse error (ping even succeeds — that only needs
 * the host:port) but REALITY/TLS/flow are never actually understood, so real
 * traffic through the tunnel fails: exactly the reported symptom (ClashMi,
 * which reads the unrelated Clash YAML format, works fine on the same node).
 *
 * Trojan (sort=14), SS/SS2022 (sort=0/1), Hysteria2 (sort=13) and TUIC
 * (sort=2) keep using the existing generic builders — no evidence those are
 * broken in Shadowrocket, and Xboard's own dialect for them differs more
 * invasively (different userinfo encoding, "obfs"/"peer" throughout); only
 * VLESS is in scope here, matching the actual reported failure.
 */
final class Shadowrocket extends Base
{
    public function getContent($user): string
    {
        $links = (new Trojan())->getContent($user);
        $links .= (new SIP002())->getContent($user);

        $uri = new Uri();
        $v2ray = new V2Ray();
        $nodes_raw = Subscribe::getUserNodes($user);

        foreach ($nodes_raw as $node_raw) {
            $cfg = NodeConfig::decode($node_raw->custom_config);
            $sort = (int) $node_raw->sort;

            if ($sort === 11) {
                if (NodeConfig::isVless($cfg)) {
                    $links .= $this->buildVless($user->uuid, $node_raw->name, $node_raw->server, NodeConfig::port($cfg, 443), $cfg) . PHP_EOL;
                    continue;
                }

                // Matches V2Ray::getContent()'s own derivation exactly, so the
                // same node's vmess JSON is byte-identical across /shadowrocket
                // and /v2ray|/general: only missing "header" entirely falls
                // back to "none" — present but without a "type" key yields ''.
                $header = $cfg['header'] ?? ['type' => 'none'];
                $header_type = (string) ($header['type'] ?? '');

                $links .= $v2ray->buildVmessJson(
                    $node_raw,
                    $user,
                    $cfg,
                    NodeConfig::port($cfg),
                    NodeConfig::security($cfg),
                    (string) ($cfg['network'] ?? 'tcp'),
                    NodeConfig::host($cfg),
                    NodeConfig::path($cfg, '/'),
                    $header_type
                ) . PHP_EOL;

                continue;
            }

            $links .= match ($sort) {
                12 => $this->buildVless($user->uuid, $node_raw->name, $node_raw->server, NodeConfig::port($cfg), $cfg) . PHP_EOL,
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
     * Shadowrocket's native vless:// dialect (see class docblock). Userinfo
     * is base64("auto:{uuid}@{host}:{port}"); REALITY/TLS state travels in
     * "tls"/"xtls" instead of "security"/"flow", and there is no "sni" alone
     * without "tls=1" alongside it.
     */
    private function buildVless(string $uuid, string $name, string $server, int $port, array $cfg): string
    {
        $userinfo = base64_encode('auto:' . $uuid . '@' . $server . ':' . $port);
        $config = [
            'tfo' => 1,
            'remark' => $name,
        ];

        $flow = NodeConfig::flow($cfg);
        if ($flow !== '') {
            $xtlsMap = ['none' => 0, 'xtls-rprx-direct' => 1, 'xtls-rprx-vision' => 2];
            if (isset($xtlsMap[$flow])) {
                $config['tls'] = 1;
                $config['xtls'] = $xtlsMap[$flow];
            }
        }

        $security = NodeConfig::security($cfg);

        if ($security === 'reality') {
            $reality = NodeConfig::realityClient($cfg);
            $config['tls'] = 1;
            $config['sni'] = $reality['server_name'];
            $config['pbk'] = $reality['public_key'];
            $config['sid'] = $reality['short_id'];
            $config['fp'] = $reality['fingerprint'];
        } elseif ($security === 'tls' || $security === 'xtls') {
            $config['tls'] = 1;
            $host = NodeConfig::host($cfg);
            if ($host !== '') {
                $config['peer'] = $host;
            }
            $config['fp'] = NodeConfig::fingerprint($cfg);
            if (NodeConfig::allowInsecure($cfg)) {
                $config['allowInsecure'] = 1;
            }
        }

        $network = NodeConfig::network($cfg, 'tcp');
        $path = NodeConfig::path($cfg);
        $host = NodeConfig::host($cfg, $server);

        switch ($network) {
            case 'ws':
                $config['obfs'] = 'websocket';
                if ($path !== '') {
                    $config['path'] = $path;
                }
                if ($host !== '') {
                    $config['obfsParam'] = $host;
                }

                break;
            case 'grpc':
                $config['obfs'] = 'grpc';
                $config['path'] = NodeConfig::serviceName($cfg);
                $config['host'] = $host;

                break;
            case 'httpupgrade':
            case 'xhttp':
                $config['obfs'] = $network;
                if ($path !== '') {
                    $config['path'] = $path;
                }
                if ($host !== '') {
                    $config['obfsParam'] = $host;
                }

                break;
            default:
                break;
        }

        $query = http_build_query($config, '', '&', PHP_QUERY_RFC3986);

        return 'vless://' . $userinfo . '?' . $query . '#' . rawurlencode($name);
    }
}
