<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Models\Node;
use App\Services\RateLimit;
use Psr\Http\Message\ResponseInterface;
use RedisException;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function array_map;
use function hash_equals;
use function implode;
use function in_array;
use function is_array;
use function json_decode;
use function rtrim;
use function strtolower;
use function trim;

/**
 * One-click XrayR install script generator, keyed off a node's existing
 * "communication key" (Node::$password) so no new secret has to be managed.
 */
final class DeployController extends BaseController
{
    /** dpanel node `sort` -> XrayR NodeType. Protocols XrayR/Xray-core cannot run are left out. */
    private const NODE_TYPE_MAP = [
        0 => 'Shadowsocks',
        1 => 'Shadowsocks',
        11 => 'Vmess',
        12 => 'Vless',
        14 => 'Trojan',
    ];

    /**
     * @throws RedisException
     */
    public function installScript(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $node = (new Node())->find($args['id']);
        $token = (string) ($request->getQueryParams()['token'] ?? '');

        if ($node === null || $token === '' || ! hash_equals((string) $node->password, $token)) {
            return $this->scriptError($response, 403, 'Token không hợp lệ hoặc đã bị thu hồi. Vào Admin > Máy chủ để lấy lệnh cài đặt mới.');
        }

        if (($_ENV['enable_rate_limit'] ?? false) && (
            ! (new RateLimit())->checkRateLimit('node_api_ip', $request->getServerParam('REMOTE_ADDR')) ||
            ! (new RateLimit())->checkRateLimit('node_api_key', $token)
        )) {
            return $this->scriptError($response, 429, 'Quá nhiều yêu cầu, vui lòng thử lại sau ít phút.');
        }

        $nodeType = self::NODE_TYPE_MAP[(int) $node->sort] ?? null;

        if ($nodeType === null) {
            return $this->scriptError(
                $response,
                400,
                'Giao thức của máy chủ này (sort=' . (int) $node->sort . ') chưa hỗ trợ cài 1 chạm qua XrayR.'
            );
        }

        $cfg = json_decode((string) $node->custom_config, true);
        if (! is_array($cfg)) {
            $cfg = [];
        }

        $apiHost = rtrim((string) ($_ENV['webAPIUrl'] ?? $_ENV['baseUrl'] ?? ''), '/');
        $apiKey = (string) ($_ENV['muKey'] ?? '');

        $configYaml = $this->buildConfigYaml($node, $nodeType, $cfg, $apiHost, $apiKey);
        $script = $this->buildScript($configYaml);

        return $response
            ->withHeader('Content-Type', 'text/x-shellscript; charset=utf-8')
            ->withHeader('Content-Disposition', 'inline; filename="install-node-' . $node->id . '.sh"')
            ->write($script);
    }

    private function scriptError(Response $response, int $status, string $message): ResponseInterface
    {
        return $response
            ->withStatus($status)
            ->withHeader('Content-Type', 'text/x-shellscript; charset=utf-8')
            ->write("#!/usr/bin/env bash\necho " . escapeshellarg($message) . " >&2\nexit 1\n");
    }

    /**
     * @param array<string, mixed> $cfg
     */
    private function buildConfigYaml(Node $node, string $nodeType, array $cfg, string $apiHost, string $apiKey): string
    {
        $security = strtolower((string) ($cfg['security'] ?? 'none'));
        $host = (string) ($cfg['host'] ?? $cfg['sni'] ?? '');
        $flow = (string) ($cfg['flow'] ?? '');
        $enableVless = $nodeType === 'Vless';
        $enableReality = $security === 'reality';
        $needsTls = in_array($security, ['tls', 'xtls'], true);

        $lines = [
            'Log:',
            '  Level: warning',
            'Nodes:',
            '  - PanelType: "SSpanel"',
            '    ApiConfig:',
            '      ApiHost: "' . $apiHost . '"',
            '      ApiKey: "' . $apiKey . '"',
            '      NodeID: ' . (int) $node->id,
            '      NodeType: ' . $nodeType,
            '      Timeout: 30',
            '      EnableVless: ' . ($enableVless ? 'true' : 'false'),
        ];

        if ($enableVless) {
            $lines[] = '      VlessFlow: "' . ($flow !== '' ? $flow : 'xtls-rprx-vision') . '"';
        }

        $lines[] = '      SpeedLimit: 0';
        $lines[] = '      DeviceLimit: 0';
        $lines[] = '    ControllerConfig:';
        $lines[] = '      ListenIP: 0.0.0.0';
        $lines[] = '      SendIP: 0.0.0.0';
        $lines[] = '      UpdatePeriodic: 60';
        $lines[] = '      EnableDNS: false';
        $lines[] = '      EnableProxyProtocol: false';

        if ($enableReality) {
            $privateKey = trim((string) ($cfg['private_key'] ?? ''));
            $shortIdsRaw = $cfg['short_ids'] ?? [(string) ($cfg['short_id'] ?? '')];
            $shortIds = is_array($shortIdsRaw) ? $shortIdsRaw : [(string) $shortIdsRaw];
            $sni = $host !== '' ? $host : 'www.microsoft.com';
            $dest = trim((string) ($cfg['dest'] ?? ($sni . ':443')));

            $lines[] = '      EnableREALITY: true';
            $lines[] = '      REALITYConfigs:';
            $lines[] = '        Show: false';
            $lines[] = '        Dest: ' . $dest;
            $lines[] = '        ServerNames:';
            $lines[] = '          - ' . $sni;
            $lines[] = '        PrivateKey: ' . ($privateKey !== '' ? $privateKey : 'REPLACE_ME_RUN_XrayR_x25519');
            $lines[] = '        ShortIds:';
            foreach ($shortIds as $sid) {
                $lines[] = '          - "' . $sid . '"';
            }
            $lines[] = '      CertConfig:';
            $lines[] = '        CertMode: none';
        } else {
            $certMode = ($needsTls && $host !== '') ? 'http' : 'none';
            $lines[] = '      CertConfig:';
            $lines[] = '        CertMode: ' . $certMode;
            if ($certMode === 'http') {
                $lines[] = '        CertDomain: "' . $host . '"';
                $lines[] = '        Email: admin@' . $host;
            }
        }

        return implode("\n", $lines) . "\n";
    }

    private function buildScript(string $configYaml): string
    {
        $lines = [
            '#!/usr/bin/env bash',
            'set -euo pipefail',
            '',
            'if [ "$(id -u)" -ne 0 ]; then',
            '    echo "Vui lòng chạy script này với quyền root (sudo bash install.sh)." >&2',
            '    exit 1',
            'fi',
            '',
            'echo "==> Cài đặt XrayR..."',
            'bash <(curl -sL https://raw.githubusercontent.com/XrayR-project/XrayR-release/master/install.sh)',
            '',
            'echo "==> Ghi cấu hình node..."',
            'mkdir -p /etc/XrayR',
            "cat > /etc/XrayR/config.yml <<'DPANEL_XRAYR_CONFIG'",
            $configYaml,
            'DPANEL_XRAYR_CONFIG',
            '',
            'echo "==> Khởi động lại XrayR..."',
            'systemctl enable XrayR',
            'systemctl restart XrayR',
            '',
            'sleep 2',
            'systemctl --no-pager status XrayR || true',
            '',
            'echo "==> Hoàn tất. Xem log bằng: journalctl -u XrayR -f"',
            '',
        ];

        return implode("\n", $lines);
    }
}
