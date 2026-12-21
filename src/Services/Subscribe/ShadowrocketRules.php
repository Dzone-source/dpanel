<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use function end;
use function explode;
use function implode;
use function in_array;
use function strtoupper;
use function trim;
use const PHP_EOL;

/**
 * Ad-block rule subscription for Shadowrocket's own "Rule Subscription"
 * feature (Rule > Subscribe > Add, separate from the proxy subscription).
 *
 * Derived live from the same curated domain list already used for the
 * "⛔️ Chặn quảng cáo" / "🛑 Chặn" policies in Clash_Group_Config's rules
 * (config/appprofile.php) — one source of truth, no second list to keep in
 * sync. GEOSITE/GEOIP entries are skipped: they need a geo database Clash
 * ships but Shadowrocket's rule engine does not resolve the same way; only
 * the literal domain-matching rule types carry over as-is.
 */
final class ShadowrocketRules extends Base
{
    private const AD_POLICIES = ['⛔️ Chặn quảng cáo', '🛑 Chặn'];

    private const PORTABLE_TYPES = ['DOMAIN', 'DOMAIN-SUFFIX', 'DOMAIN-KEYWORD'];

    public function getContent($user): string
    {
        $rules = $_ENV['Clash_Group_Config']['rules'] ?? [];
        $lines = [];
        $seen = [];

        foreach ($rules as $rule) {
            $parts = explode(',', (string) $rule);
            $policy = trim((string) end($parts));

            if (! in_array($policy, self::AD_POLICIES, true)) {
                continue;
            }

            $type = strtoupper(trim($parts[0] ?? ''));

            if (! in_array($type, self::PORTABLE_TYPES, true)) {
                continue;
            }

            $value = trim($parts[1] ?? '');

            if ($value === '') {
                continue;
            }

            $key = $type . ',' . $value;
            if (isset($seen[$key])) {
                continue;
            }
            $seen[$key] = true;

            $lines[] = $key . ',REJECT';
        }

        // Broader general-web ad coverage (not just Google/YouTube) from
        // ACL4SSR's BanAD.list — see RemoteAdBlockList for source/caveats.
        foreach (RemoteAdBlockList::fetch() as $fragment) {
            if (isset($seen[$fragment])) {
                continue;
            }
            $seen[$fragment] = true;

            $lines[] = $fragment . ',REJECT';
        }

        if ($lines === []) {
            return '';
        }

        return implode(PHP_EOL, $lines) . PHP_EOL;
    }
}
