<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use GuzzleHttp\Client;
use Throwable;
use function dirname;
use function explode;
use function file_get_contents;
use function file_put_contents;
use function filemtime;
use function in_array;
use function is_dir;
use function is_readable;
use function mkdir;
use function str_starts_with;
use function strtoupper;
use function time;
use function trim;
use const BASE_PATH;

/**
 * ACL4SSR's BanAD.list (github.com/ACL4SSR/ACL4SSR, 7k+ stars, actively
 * maintained) — typed Surge/Clash rule lines covering general ad networks
 * (adnxs, criteo, taboola, openx, ...), not just Google/YouTube. The source
 * has no policy column (it's meant to be merged into a Clash config, which
 * supplies one externally), so ShadowrocketRules appends ",REJECT" itself.
 *
 * Fetched with a 12h file cache + short timeout, same idiom as
 * LoginWallpaperApi/LoginWallpaperCache: a slow/unreachable/renamed upstream
 * degrades to the last good cache (or an empty list) rather than breaking
 * the whole ad-block rule subscription.
 */
final class RemoteAdBlockList
{
    private const URL = 'https://raw.githubusercontent.com/ACL4SSR/ACL4SSR/master/Clash/BanAD.list';

    private const CACHE_TTL = 43200;

    private const ALLOWED_TYPES = ['DOMAIN', 'DOMAIN-SUFFIX', 'DOMAIN-KEYWORD'];

    /**
     * @return list<string> "TYPE,value" fragments, no policy column
     */
    public static function fetch(?callable $httpGet = null, ?string $cacheFile = null): array
    {
        $cacheFile ??= BASE_PATH . '/storage/framework/cache/acl4ssr_banad.txt';

        $cached = self::readCache($cacheFile);
        if ($cached !== []) {
            return $cached;
        }

        $body = self::request($httpGet);
        $rules = self::parse((string) $body);

        if ($rules !== []) {
            self::writeCache($cacheFile, $body);
        }

        return $rules;
    }

    /**
     * @return list<string>
     */
    public static function parse(string $body): array
    {
        $rules = [];

        foreach (explode("\n", $body) as $line) {
            $line = trim($line);

            if ($line === '' || str_starts_with($line, '#')) {
                continue;
            }

            $parts = explode(',', $line);
            $type = strtoupper(trim($parts[0] ?? ''));
            $value = trim($parts[1] ?? '');

            if ($value === '' || ! in_array($type, self::ALLOWED_TYPES, true)) {
                continue;
            }

            $rules[] = $type . ',' . $value;
        }

        return $rules;
    }

    private static function request(?callable $httpGet): ?string
    {
        $httpGet ??= self::defaultHttpGet(...);

        try {
            return $httpGet(self::URL);
        } catch (Throwable) {
            return null;
        }
    }

    private static function defaultHttpGet(string $url): ?string
    {
        $client = new Client(['timeout' => 8, 'http_errors' => false]);
        $response = $client->get($url);

        if ($response->getStatusCode() !== 200) {
            return null;
        }

        return (string) $response->getBody();
    }

    /**
     * @return list<string>
     */
    private static function readCache(string $cacheFile): array
    {
        if (! is_readable($cacheFile)) {
            return [];
        }

        $mtime = filemtime($cacheFile);
        if ($mtime === false || $mtime < time() - self::CACHE_TTL) {
            return [];
        }

        return self::parse((string) file_get_contents($cacheFile));
    }

    private static function writeCache(string $cacheFile, string $body): void
    {
        $dir = dirname($cacheFile);
        if (! is_dir($dir) && ! mkdir($dir, 0777, true) && ! is_dir($dir)) {
            return;
        }

        file_put_contents($cacheFile, $body);
    }
}
