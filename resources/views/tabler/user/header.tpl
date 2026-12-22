<!doctype html>
<html lang="vi">

<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover"/>
    <meta name="theme-color" content="#e11d2e"/>
    <meta name="apple-mobile-web-app-capable" content="yes"/>
    <meta http-equiv="X-UA-Compatible" content="ie=edge"/>
    <meta name="referrer" content="never">
    <title>{$config['appName']}</title>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:ital,wght@0,400;0,500;0,600;0,700;0,800;1,400;1,500&family=Noto+Sans:ital,wght@0,400;0,500;0,600;0,700;1,400&display=swap" rel="stylesheet"/>
    <link href="https://{$config['jsdelivr_url']}/npm/@tabler/core@1.0.0-beta20/dist/css/tabler.min.css" rel="stylesheet"/>
    <link href="/assets/css/tabler-icons.min.css?v=3.31.0" rel="stylesheet"/>
    <link href="/assets/css/gopass.css?v=20260903pexels" rel="stylesheet"/>
    <link href="/assets/css/portal.css?v=2" rel="stylesheet"/>
    <script src="/assets/js/fuck.min.js"></script>
    <script src="https://{$config['jsdelivr_url']}/npm/qrcode_js@latest/qrcode.min.js"></script>
    <script src="https://{$config['jsdelivr_url']}/npm/clipboard@latest/dist/clipboard.min.js"></script>
    <script src="https://{$config['jsdelivr_url']}/npm/htmx.org@2.0.4/dist/htmx.min.js"></script>
    <script>
        (function () {
            var mode = parseInt('{$user->is_dark_mode}', 10) || 0;
            function resolveTheme() {
                if (mode === 1) return 'dark';
                if (mode === 0) return 'light';
                return window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
            }
            function applyTheme() {
                var theme = resolveTheme();
                document.documentElement.setAttribute('data-bs-theme', theme);
                var meta = document.querySelector('meta[name="theme-color"]');
                if (meta) meta.setAttribute('content', theme === 'dark' ? '#111111' : '#e11d2e');
            }
            applyTheme();
            if (mode === 2) {
                window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', applyTheme);
            }
            window.__gopassResolveTheme = resolveTheme;
        })();
    </script>
</head>

{if $user->is_dark_mode == 1}
<body class="gopass-theme gopass-portal" data-bs-theme="dark" data-gopass-theme-mode="1">
{elseif $user->is_dark_mode == 2}
<body class="gopass-theme gopass-portal" data-bs-theme="auto" data-gopass-theme-mode="2">
{else}
<body class="gopass-theme gopass-portal" data-bs-theme="light" data-gopass-theme-mode="0">
{/if}
<script>
    (function () {
        var mode = document.body.getAttribute('data-gopass-theme-mode');
        if (mode === '2') {
            var theme = window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
            document.body.setAttribute('data-bs-theme', theme);
            document.documentElement.setAttribute('data-bs-theme', theme);
        } else if (mode === '1' || mode === '0') {
            document.documentElement.setAttribute('data-bs-theme', mode === '1' ? 'dark' : 'light');
        }
    })();
</script>

<div id="gopass-sidebar-overlay" class="gopass-sidebar-overlay"></div>

<div class="gopass-app">
    <aside id="gopass-sidebar" class="gopass-sidebar">
        <div class="gopass-sidebar-brand">
            <img src="/images/uim-logo-round_48x48.png" height="36" width="36" alt="{$config['appName']}">
            <span>{$config['appName']}</span>
        </div>

        <div class="gopass-sidebar-user">
            <div class="d-flex align-items-center gap-2">
                <span class="avatar avatar-sm" style="background-image: url({$user->dice_bear})"></span>
                <div>
                    <div class="user-name">{$user->user_name}</div>
                    <div class="user-email">{$user->email}</div>
                </div>
            </div>
        </div>

        <nav class="gopass-nav">
            <a class="gopass-nav-link" href="/user">
                <i class="ti ti-home"></i> Trang chủ
            </a>
            <a class="gopass-nav-link" href="/user/product">
                <i class="ti ti-shopping-cart"></i> Mua gói
            </a>
            <a class="gopass-nav-link" href="/user/history">
                <i class="ti ti-receipt"></i> Lịch sử
            </a>
            <a class="gopass-nav-link" href="/user/help">
                <i class="ti ti-lifebuoy"></i> Hỗ trợ
            </a>
            <a class="gopass-nav-link" href="/user/account">
                <i class="ti ti-user"></i> Tài khoản
            </a>

            {if $user->is_admin}
            <div class="gopass-nav-section">Quản trị</div>
            <a class="gopass-nav-link" href="/admin">
                <i class="ti ti-dashboard"></i> Bảng quản trị
            </a>
            {/if}
        </nav>
    </aside>

    <div class="gopass-content">
        <header class="gopass-topbar">
            <div class="d-flex align-items-center gap-2 min-w-0">
                <button id="gopass-sidebar-toggle" class="gopass-sidebar-toggle" type="button" aria-label="Menu">
                    <i class="ti ti-menu-2"></i>
                </button>
                <div class="min-w-0">
                    <div class="fw-bold text-truncate d-md-none" style="font-size:0.95rem;letter-spacing:-0.02em">
                        {$config['appName']}
                    </div>
                    <span class="text-secondary d-none d-md-inline" style="font-size:0.85rem">
                        Xin chào, <strong>{$user->user_name}</strong>
                    </span>
                </div>
            </div>
            <div class="d-flex align-items-center gap-1 gap-sm-2 flex-shrink-0">
                {if $user->is_admin}
                <a href="/admin" class="btn btn-ghost-secondary btn-sm" title="Quản trị">
                    <i class="ti ti-settings"></i>
                    <span class="d-none d-sm-inline ms-1">Quản trị</span>
                </a>
                {/if}
                <button id="gopass-theme-toggle" class="btn btn-ghost-secondary btn-sm"
                        type="button"
                        hx-post="/user/switch_theme_mode"
                        hx-swap="none"
                        hx-vals='js:{ prefers_dark: window.matchMedia("(prefers-color-scheme: dark)").matches ? "1" : "0" }'
                        title="{if $user->is_dark_mode == 1}Chế độ sáng{else}Chế độ tối{/if}">
                    {if $user->is_dark_mode == 1}
                    <i class="ti ti-sun"></i>
                    {else}
                    <i class="ti ti-moon" id="gopass-theme-toggle-icon"></i>
                    {/if}
                </button>
                <a href="/user/logout" class="btn btn-ghost-danger btn-sm">
                    <i class="ti ti-logout"></i>
                    <span class="d-none d-sm-inline ms-1">Đăng xuất</span>
                </a>
            </div>
        </header>

        <main class="gopass-main">
