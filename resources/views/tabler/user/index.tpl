{include file='user/header.tpl'}

<style>
/* Animation classes for collapsible sections */
.collapsible-section {
    transition: all 0.35s ease;
    overflow: hidden;
}

.collapsible-section.collapsing {
    opacity: 0.3;
    transform: scale(0.98);
}

.collapsible-section.expanded {
    opacity: 1;
    transform: scale(1);
}

/* Client item hover effects */
.client-item:hover {
    border-color: var(--tblr-primary) !important;
    box-shadow: 0 0.125rem 0.25rem rgba(0, 0, 0, 0.075);
}

/* Copy button feedback */
.copy.copied {
    background-color: var(--tblr-success) !important;
    border-color: var(--tblr-success) !important;
}

.recommended-section {
    background: rgba(var(--tblr-primary-rgb), 0.1);
    border: 1px solid rgba(var(--tblr-primary-rgb), 0.2);
}

.client-item {
    transition: all 0.3s;
}

.client-item:hover {
    background: var(--tblr-bg-surface-secondary);
    transform: translateX(5px);
}

@media (max-width: 576px) {
    .client-item:hover {
        transform: none;
    }
    
    .client-item .btn-group-vertical {
        margin-top: 0.5rem;
    }
    
    .recommended-section h4 {
        font-size: 1rem;
    }
    
    .page-title {
        font-size: 1.5rem;
    }
    
    .copy button {
        word-break: keep-all;
        white-space: nowrap;
    }
    
    /* Enhanced mobile button styles */
    .btn-group-vertical .btn {
        padding: 0.75rem 1rem;
        font-size: 0.9rem;
        min-height: 44px; /* iOS recommended touch target */
    }
    
    .btn-group-vertical {
        gap: 0.5rem;
    }
    
    .client-item {
        padding: 1rem !important;
    }
    
    /* Recommended client cards on mobile */
    .recommended-section .card-body {
        padding: 1rem;
    }
    
    .recommended-section .btn-group {
        flex-wrap: wrap;
        gap: 0.5rem;
        justify-content: center;
    }
    
    .recommended-section .btn-group-vertical {
        align-items: stretch;
        width: 100%;
    }
    
    .recommended-section .btn {
        flex: 1 1 auto;
        min-width: 100px;
    }
}

/* Kiểu accordion */
.accordion-button:not(.collapsed) {
    background: var(--tblr-primary-lt);
    color: var(--tblr-primary);
}

/* Hiệu ứng làm mờ thông tin nhạy cảm */
.spoiler {
    filter: blur(5px);
    transition: filter 0.3s;
}

.spoiler:hover {
    filter: none;
}
</style>

<div class="page-wrapper">
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-cards">
                <div class="col-12">
                    <div class="row row-cards gopass-info-grid">
                        <div class="col-12">
                            <div class="card gopass-stat-card{if $plan_card.cta} gopass-stat-card--cta{/if}{if $plan_card.buy_new} gopass-stat-card--buy{/if}">
                                <div class="card-body">
                                    <div class="gopass-stat-tile">
                                        <div class="gopass-stat-tile-top">
                                            <div class="gopass-stat-icon {$plan_card.gradient}">
                                                <i class="ti {$plan_card.icon}"></i>
                                            </div>
                                        </div>
                                        <div class="gopass-stat-main">
                                            <div class="gopass-stat-text">
                                                <div class="gopass-stat-value">{$plan_card.value}</div>
                                                {if $plan_card.subvalue ne ''}
                                                <div class="gopass-stat-subvalue">{$plan_card.subvalue}</div>
                                                {/if}
                                            </div>
                                            {if $plan_card.cta}
                                            <a href="{$plan_card.action_url}" class="btn btn-primary gopass-stat-tile-btn">
                                                <i class="ti ti-shopping-cart"></i>
                                                <span>{$plan_card.cta_label}</span>
                                            </a>
                                            {elseif $plan_card.buy_new}
                                            <a href="{$plan_card.action_url}" class="btn gopass-stat-buy-new gopass-stat-tile-btn">
                                                <i class="ti ti-shopping-cart"></i>
                                                <span>{$plan_card.buy_new_label}</span>
                                            </a>
                                            {/if}
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-lg-6 col-sm-12">
                    <div class="card">
                        <div class="card-header gopass-quick-header">
                            <h3 class="card-title">Cấu hình nhanh</h3>
                            <a href="{$device_info.action_url}" class="gopass-device-chip" aria-label="{$device_info.title}">
                                <i class="ti ti-devices"></i>
                                <span class="gopass-device-chip-label">Thiết bị</span>
                                <strong id="live-online-devices" data-live="online-devices">{$device_info.value}</strong>
                            </a>
                        </div>
                        <div class="card-body">
                            <div class="mb-4 gopass-onetap">
                                <h4 class="mb-3">
                                    <i class="ti ti-bolt"></i> Kích hoạt ClashMi — 2 bước
                                </h4>

                                <div class="gopass-onetap-step">
                                    <span class="gopass-onetap-step-num">1</span>
                                    <div class="gopass-onetap-step-body">
                                        <strong>Chưa có ClashMi?</strong>
                                        <span>Tải về máy — chỉ cần làm 1 lần</span>
                                    </div>
                                    <a href="#" id="onetap-download-clashmi" class="btn btn-outline-primary" rel="noopener">
                                        <i class="ti ti-download"></i> Tải app
                                    </a>
                                </div>

                                <div class="gopass-onetap-step">
                                    <span class="gopass-onetap-step-num">2</span>
                                    <div class="gopass-onetap-step-body">
                                        <strong>Đã có ClashMi rồi?</strong>
                                        <span>Bấm nút lớn bên dưới, gói sẽ tự động thêm vào app</span>
                                    </div>
                                </div>
                                <a href="#" id="sub-open-clashmi" class="btn btn-success gopass-onetap-cta" rel="noopener">
                                    <i class="ti ti-rocket"></i>
                                    Mở ClashMi &amp; cài đặt tự động
                                </a>

                                <div class="text-center mt-3">
                                    <button type="button" class="btn btn-link btn-sm text-secondary p-0" data-bs-toggle="collapse"
                                            data-bs-target="#manual-sub-link" aria-expanded="false">
                                        Không mở được app? Lấy link dán thủ công
                                    </button>
                                </div>
                                <div class="collapse mt-2" id="manual-sub-link">
                                    <div class="gopass-sub-row gopass-sub-row--compact">
                                        <div class="gopass-sub-row-head">
                                            <strong>Link đăng ký ClashMi</strong>
                                            <span>Sao chép rồi dán thủ công vào ClashMi nếu nút "Mở app" không hoạt động</span>
                                        </div>
                                        <div class="gopass-sub-row-controls">
                                            <input type="text" class="form-control" value="{$UniversalSub}/clash" readonly id="sub-link-clashmi">
                                            <div class="gopass-sub-row-btns">
                                                <button class="btn btn-primary copy" type="button" data-clipboard-text="{$UniversalSub}/clash">
                                                    <i class="ti ti-copy"></i> Sao chép
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="text-center">
                                <button class="btn btn-ghost-primary gopass-advanced-toggle" type="button" data-bs-toggle="collapse"
                                        data-bs-target="#all-platforms" aria-expanded="false" aria-controls="all-platforms">
                                    <i class="ti ti-package"></i>
                                    App khác & định dạng nâng cao
                                    <i class="ti ti-chevron-down ms-1 gopass-advanced-chevron"></i>
                                </button>
                            </div>

                            <div class="collapse mt-3" id="all-platforms">
                                <div class="recommended-section p-3 bg-primary-lt rounded mb-3">
                                    <h4 class="mb-1">
                                        App đề xuất cho <span id="detected-os" class="text-primary">Windows</span>
                                    </h4>
                                    <p class="text-muted small mb-3">Tải app → dán link đã sao chép, hoặc bấm Mở app</p>
                                    <div class="row g-3" id="format-clients">
                                    </div>
                                    <div class="row g-3 mt-1" id="recommended-clients">
                                    </div>
                                </div>

                                <div class="accordion" id="platform-accordion">
                                </div>
                                
                                <div class="mt-3 p-3 bg-secondary-lt rounded">
                                    <h5 class="mb-2">Định dạng đăng ký nâng cao</h5>
                                    <div class="small text-muted mb-2">Nếu bạn cần liên kết đăng ký theo định dạng cụ thể:</div>
                                    <div class="btn-group btn-group-sm flex-wrap">
                                        <button class="btn btn-outline-secondary copy" data-clipboard-text="{$UniversalSub}/general">
                                            General (base64)
                                        </button>
                                        <button class="btn btn-outline-secondary copy" data-clipboard-text="{$UniversalSub}/json">
                                            Định dạng JSON
                                        </button>
                                        <button class="btn btn-outline-secondary copy" data-clipboard-text="{$UniversalSub}/v2rayjson">
                                            V2Ray JSON
                                        </button>
                                        {if $public_setting['enable_ss_sub']}
                                        <button class="btn btn-outline-secondary copy" data-clipboard-text="{$UniversalSub}/sip008">
                                            SIP008
                                        </button>
                                        <button class="btn btn-outline-secondary copy" data-clipboard-text="{$UniversalSub}/ss">
                                            Shadowsocks
                                        </button>
                                        {/if}
                                        {if $public_setting['enable_v2_sub']}
                                        <button class="btn btn-outline-secondary copy" data-clipboard-text="{$UniversalSub}/v2ray">
                                            V2Ray
                                        </button>
                                        {/if}
                                        {if $public_setting['enable_trojan_sub']}
                                        <button class="btn btn-outline-secondary copy" data-clipboard-text="{$UniversalSub}/trojan">
                                            Trojan
                                        </button>
                                        {/if}
                                        <button class="btn btn-outline-secondary copy" data-clipboard-text="{$UniversalSub}/clash">
                                            Clash / Meta
                                        </button>
                                        <button class="btn btn-outline-secondary copy" data-clipboard-text="{$UniversalSub}/singbox">
                                            Sing-box
                                        </button>
                                        <button class="btn btn-outline-secondary copy" data-clipboard-text="{$UniversalSub}/uri">
                                            URI (VLESS/Hy2/AnyTLS)
                                        </button>
                                    </div>
                                </div>
                                
                                <div class="mt-3">
                                    <button class="btn btn-ghost-secondary w-100" type="button" data-bs-toggle="collapse" 
                                            data-bs-target="#connection-info" aria-expanded="false">
                                        <i class="ti ti-info-circle"></i> 
                                        Xem thông tin kết nối
                                        <i class="ti ti-chevron-down ms-1"></i>
                                    </button>
                                    <div class="collapse mt-2" id="connection-info">
                                        <div class="p-3 bg-light rounded">
                                            <div class="table-responsive">
                                                <table class="table table-sm mb-0">
                                                    <tbody>
                                                    <tr>
                                                        <td class="text-muted" style="width: 100px;">Cổng</td>
                                                        <td><code>{$user->port}</code></td>
                                                    </tr>
                                                    <tr>
                                                        <td class="text-muted">Mật khẩu kết nối</td>
                                                        <td><code class="spoiler">{$user->passwd}</code></td>
                                                    </tr>
                                                    <tr>
                                                        <td class="text-muted">UUID</td>
                                                        <td><code class="spoiler" style="font-size: 0.8em;">{$user->uuid}</code></td>
                                                    </tr>
                                                    <tr>
                                                        <td class="text-muted">Phương thức mã hóa</td>
                                                        <td><code>{$user->method}</code></td>
                                                    </tr>
                                                    </tbody>
                                                </table>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-6 col-sm-12">
                    <div class="vstack gap-3">
                        <div class="card gopass-traffic-card">
                            <div class="card-body">
                                <div class="gopass-traffic-head">
                                    <div>
                                        <h3 class="card-title mb-1">Sử dụng lưu lượng</h3>
                                        <div class="gopass-traffic-sub">
                                            {if $user->transfer_enable > 0}
                                            Tổng gói: <strong>{$user->enableTraffic()}</strong>
                                            {else}
                                            Chưa có gói lưu lượng
                                            {/if}
                                        </div>
                                    </div>
                                    {if $user->transfer_enable > 0}
                                    <div class="gopass-traffic-remain-badge">
                                        {$user->unusedTrafficPercent()|string_format:"%.0f"}% còn lại
                                    </div>
                                    {else}
                                    <div class="gopass-traffic-remain-badge gopass-traffic-remain-badge--empty">
                                        Chưa kích hoạt
                                    </div>
                                    {/if}
                                </div>

                                {if $user->transfer_enable > 0}
                                {assign var=last_pct value=$user->lastUsedTrafficPercent()}
                                {assign var=today_pct value=$user->todayUsedTrafficPercent()}
                                <div class="gopass-traffic-bar progress" role="progressbar"
                                     aria-label="Tiến độ lưu lượng"
                                     aria-valuenow="{math equation='a+b' a=$last_pct b=$today_pct}"
                                     aria-valuemin="0" aria-valuemax="100">
                                    {if $last_pct > 0}
                                    <div class="progress-bar gopass-traffic-bar-used"
                                         style="width: {$last_pct}%"></div>
                                    {/if}
                                    {if $today_pct > 0}
                                    <div class="progress-bar gopass-traffic-bar-today"
                                         style="width: {$today_pct}%"></div>
                                    {/if}
                                    {if $last_pct == 0 && $today_pct == 0}
                                    <div style="width:100%"></div>
                                    {/if}
                                </div>
                                {/if}

                                <div class="gopass-traffic-stats">
                                    <div class="gopass-traffic-stat gopass-traffic-stat--used">
                                        <div class="gopass-traffic-stat-label">
                                            <span class="gopass-traffic-dot"></span>
                                            Đã dùng
                                        </div>
                                        <div class="gopass-traffic-stat-value">{$user->usedTraffic()}</div>
                                    </div>
                                    <div class="gopass-traffic-stat gopass-traffic-stat--today">
                                        <div class="gopass-traffic-stat-label">
                                            <span class="gopass-traffic-dot"></span>
                                            Hôm nay
                                        </div>
                                        <div class="gopass-traffic-stat-value">{$user->todayUsedTraffic()}</div>
                                    </div>
                                    <div class="gopass-traffic-stat gopass-traffic-stat--left">
                                        <div class="gopass-traffic-stat-label">
                                            <span class="gopass-traffic-dot"></span>
                                            Còn lại
                                        </div>
                                        <div class="gopass-traffic-stat-value">{$user->unusedTraffic()}</div>
                                    </div>
                                </div>

                                {if $user->class === 0}
                                <a href="/user/product" class="btn btn-primary w-100 gopass-traffic-cta">
                                    <i class="ti ti-shopping-cart"></i>
                                    Đến cửa hàng mua gói dịch vụ
                                </a>
                                {else}
                                <div class="gopass-traffic-expire">
                                    <i class="ti ti-calendar-event"></i>
                                    <span>
                                        Gói <strong>LV. {$user->class}</strong> hết hạn sau
                                        <strong>{$class_expire_days} ngày</strong>
                                        <span class="gopass-traffic-expire-date">({$user->class_expire})</span>
                                    </span>
                                </div>
                                {/if}
                            </div>
                        </div>
                        {if $public_setting['traffic_log']}
                        <div class="card mb-0">
                            <div class="card-body">
                                <h3 class="card-title">Lưu lượng theo giờ</h3>
                                <div id="traffic-log"></div>
                            </div>
                        </div>
                        {/if}
                    </div>
                </div>
                {if $public_setting['enable_checkin']}
                <div class="col-lg-6 col-sm-12">
                    <div class="card">
                        <div class="card-stamp">
                            <div class="card-stamp-icon bg-green">
                                <i class="ti ti-check"></i>
                            </div>
                        </div>
                        <div class="card-body">
                            <h3 class="card-title">Điểm danh hàng ngày</h3>
                            <p>
                                Điểm danh để nhận lưu lượng trong khoảng
                                {if $public_setting['checkin_min'] !== $public_setting['checkin_max']}
                                &nbsp;
                                <code>{$public_setting['checkin_min']} MB</code>
                                đến
                                <code>{$public_setting['checkin_max']} MB</code>
                                {else}
                                <code>{$public_setting['checkin_min']} MB</code>
                                {/if}
                            </p>
                            <p>
                                Lần điểm danh gần nhất: <code id="last-checkin-time">{$user->lastCheckInTime()}</code>
                            </p>
                        </div>
                        <div class="card-footer">
                            <div class="d-flex">
                                {if !$user->isAbleToCheckin()}
                                <button id="check-in" class="btn btn-primary ms-auto" disabled>Đã điểm danh</button>
                                {else}
                                {if $public_setting['enable_checkin_captcha']}
                                {include file='captcha/div.tpl'}
                                {/if}
                                <button id="check-in" class="btn btn-primary ms-auto"
                                    hx-post="/user/checkin" hx-swap="none" hx-vals='js:{
                                    {if $public_setting['enable_checkin_captcha']}
                                    {include file='captcha/ajax.tpl'}
                                    {/if}
                                    }'>
                                    Điểm danh
                                </button>
                                {/if}
                            </div>
                        </div>
                    </div>
                </div>
                {/if}
                <div class="col-lg-6 col-sm-12">
                    <div class="card">
                        <div class="ribbon ribbon-top bg-yellow">
                            <i class="ti ti-bell-ringing icon"></i>
                        </div>
                        <div class="card-body">
                            <h3 class="card-title">
                                Thông báo ghim
                                {if $ann !== null}
                                <span class="card-subtitle">{$ann->date}</span>
                                {/if}
                            </h3>
                            <p class="text-secondary">
                                {if $ann !== null}
                                {$ann->content}
                                {else}
                                Chưa có thông báo
                                {/if}
                            </p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    {if $public_setting['enable_checkin_captcha'] && $user->isAbleToCheckin()}
        {include file='captcha/js.tpl'}
    {/if}

    <script>
        (function () {
            const el = document.getElementById('live-online-devices');
            if (!el) {
                return;
            }

            const refreshOnlineDevices = () => {
                fetch('/user/online-devices', {
                    credentials: 'same-origin',
                    headers: { 'Accept': 'application/json' }
                })
                    .then((res) => res.ok ? res.json() : null)
                    .then((payload) => {
                        if (payload && payload.ret === 1 && payload.data && payload.data.display) {
                            el.textContent = payload.data.display;
                        }
                    })
                    .catch(() => {});
            };

            setInterval(refreshOnlineDevices, 15000);
            document.addEventListener('visibilitychange', () => {
                if (document.visibilityState === 'visible') {
                    refreshOnlineDevices();
                }
            });
        })();
    </script>

    {if $public_setting['traffic_log']}
    <script src="//{$config['jsdelivr_url']}/npm/@tabler/core@latest/dist/libs/apexcharts/dist/apexcharts.min.js"></script>
    <script>
        function getTrafficChartConfig(trafficData) {
            return {
                chart: {
                    type: "line",
                    fontFamily: "inherit",
                    height: '100%',
                    parentHeightOffset: 0,
                    toolbar: {
                        show: false
                    },
                    animations: {
                        enabled: false
                    }
                },
                stroke: {
                    curve: "smooth"
                },
                fill: {
                    opacity: 1
                },
                series: [
                    {
                        name: "Lưu lượng sử dụng (MB)",
                        data: trafficData
                    }
                ],
                tooltip: {
                    theme: "dark"
                },
                grid: {
                    padding: {
                        top: -20,
                        right: 0,
                        left: 0,
                        bottom: 0
                    },
                    strokeDashArray: 4
                },
                xaxis: {
                    title: {
                        text: "Giờ"
                    },
                    labels: {
                        padding: 0
                    },
                    tooltip: {
                        enabled: false
                    },
                    axisBorder: {
                        show: false
                    },
                    categories: [
                        "00", "01", "02", "03", "04", "05", "06", "07", "08", "09", "10", "11",
                        "12", "13", "14", "15", "16", "17", "18", "19", "20", "21", "22", "23"
                    ]
                },
                yaxis: {
                    title: {
                        text: "Lưu lượng sử dụng (MB)",
                        rotate: -90
                    },
                    labels: {
                        padding: 14
                    }
                },
                colors: ["#FF4500"],
                legend: {
                    show: false
                }
            };
        }
        
        function initTrafficChart() {
            const chartElement = document.getElementById('traffic-log');
            if (!chartElement || !window.ApexCharts) return;
            
            try {
                const chart = new ApexCharts(chartElement, getTrafficChartConfig({$traffic_logs}));
                chart.render();
            } catch (error) {
                console.error('Khởi tạo biểu đồ lưu lượng thất bại:', error);
            }
        }
        
        document.addEventListener("DOMContentLoaded", function () {
            initTrafficChart();
        });
    </script>
    {/if}

    <script>
    window.APP_CONFIG = {
        enableR2Download: {if $config['enable_r2_client_download']}true{else}false{/if},
        universalSubUrl: "{$UniversalSub}",
        appName: "{$config['appName']}",
        enableSsSub: {if $public_setting['enable_ss_sub']}true{else}false{/if},
        enableV2Sub: {if $public_setting['enable_v2_sub']}true{else}false{/if},
        enableTrojanSub: {if $public_setting['enable_trojan_sub']}true{else}false{/if}
    };
    
    const platformIcons = {$platformIcons};

    const clientRecommendations = {$clientData};
    
    {literal}
    function detectOS() {
        const userAgent = navigator.userAgent;
        if (userAgent.indexOf("Win") !== -1) return "Windows";
        if (userAgent.indexOf("Mac") !== -1) return "macOS";
        if (userAgent.indexOf("Android") !== -1) return "Android";
        if (userAgent.match(/iPhone|iPad|iPod/i)) return "iOS";
        if (userAgent.indexOf("Linux") !== -1) return "Linux";
        return "Windows"; // default
    }
    

    const CONFIG = {
        ANIMATION_DURATION: 350,        // Thời gian hiệu ứng (ms)
        FEEDBACK_TIMEOUT: 2000,         // Thời gian hiển thị phản hồi (ms)
        CLIPBOARD_SUCCESS_TEXT: 'Đã sao chép',
        CLIPBOARD_ERROR_TEXT: 'Sao chép thất bại, vui lòng chọn và sao chép thủ công',
        CLASSES: {
            BTN_GROUP_MOBILE: 'btn-group-vertical',
            BTN_GROUP_DESKTOP: 'btn-group btn-group-sm', 
            MOBILE_ONLY: 'd-md-none w-100',
            DESKTOP_ONLY: 'd-none d-md-flex',
            MOBILE_SM: 'd-sm-none w-100',
            DESKTOP_SM: 'd-none d-sm-flex'
        },
        BUTTONS: {
            download: { icon: 'ti-download', text: 'Tải app', class: 'btn-primary' },
            downloadAppStore: { icon: 'ti-brand-appstore', text: 'App Store', class: 'btn-primary' },
            copy: { icon: 'ti-copy', text: 'Sao chép', class: 'btn-primary copy' },
            import: { icon: 'ti-external-link', text: 'Mở app', class: 'btn-success' },
            importRecommended: { icon: 'ti-external-link', text: 'Mở app', class: 'btn-success' }
        },
        // App chính trên dashboard — ưu tiên ClashMi (ổn định hơn Hiddify trên Trojan/XrayR)
        PREFERRED_CLIENTS: {
            Windows: ['ClashMi', 'Clash Verge Rev'],
            macOS: ['ClashMi', 'Clash Verge Rev'],
            Android: ['ClashMi', 'CMFA'],
            iOS: ['ClashMi', 'SFI'],
            Linux: ['ClashMi', 'Clash Verge Rev']
        }
    };

    function safeInit(fn, name) {
        try {
            fn();
        } catch (error) {
            console.error(`${name} khởi tạo thất bại:`, error);
        }
    }
    
    function createElement(tag, className, content) {
        const element = document.createElement(tag);
        if (className) element.className = className;
        if (content) element.textContent = content;
        return element;
    }
    
    function createIcon(iconClass) {
        const icon = createElement('i', 'ti ' + iconClass);
        return icon;
    }
    
    function createButton(type, options = {}) {
        const { client, url, isMobile, isRecommended } = options;
        const btnConfig = CONFIG.BUTTONS[type];
        
        let config = { ...btnConfig };
        if (type === 'download' && client?.isAppStore) {
            config = CONFIG.BUTTONS.downloadAppStore;
        } else if (type === 'import' && isRecommended) {
            config = CONFIG.BUTTONS.importRecommended;
        }
        
        const btn = createElement(type === 'copy' ? 'button' : 'a', 'btn ' + config.class);
        
        if (type === 'copy') {
            btn.setAttribute('data-clipboard-text', url);
        } else {
            btn.href = url;
            if (type === 'download' && client?.isAppStore) {
                btn.target = '_blank';
            }
        }
        
        btn.appendChild(createIcon(config.icon));
        btn.appendChild(document.createTextNode(' ' + config.text));
        
        return btn;
    }
    
    function createResponsiveButtonGroups(client, urls, isRecommended = false) {
        const { downloadUrl, subUrl, importUrl } = urls;
        const buttons = [];

        // format cards: Sao chép + Mở app (same look as recommended)
        // recommended cards: Tải app + Mở app
        const buttonConfigs = client?.formatOnly
            ? [
                { type: 'copy', url: subUrl },
                { type: 'import', url: importUrl }
            ]
            : isRecommended
            ? [
                { type: 'download', url: downloadUrl, needsClient: true },
                { type: 'import', url: importUrl }
            ]
            : [
                { type: 'download', url: downloadUrl, needsClient: true },
                { type: 'copy', url: subUrl },
                { type: 'import', url: importUrl }
            ];
        
        const variants = [
            { 
                isMobile: true, 
                classes: isRecommended ? 
                    `${CONFIG.CLASSES.BTN_GROUP_MOBILE} ${CONFIG.CLASSES.MOBILE_ONLY}` :
                    `${CONFIG.CLASSES.BTN_GROUP_MOBILE} ${CONFIG.CLASSES.MOBILE_SM}`
            },
            { 
                isMobile: false, 
                classes: isRecommended ?
                    `${CONFIG.CLASSES.BTN_GROUP_DESKTOP.replace('btn-group-sm', '')} ${CONFIG.CLASSES.DESKTOP_ONLY}` :
                    `${CONFIG.CLASSES.BTN_GROUP_DESKTOP} ${CONFIG.CLASSES.DESKTOP_SM}`
            }
        ];
        
        variants.forEach(variant => {
            const group = createElement('div', variant.classes);
            
            buttonConfigs.forEach(btnConfig => {
                if (btnConfig.type === 'import' && !btnConfig.url) return;
                if (btnConfig.type === 'download' && !btnConfig.url) return;
                const options = {
                    client: btnConfig.needsClient ? client : null,
                    url: btnConfig.url,
                    isMobile: variant.isMobile,
                    isRecommended: isRecommended || !!client?.formatOnly
                };
                group.appendChild(createButton(btnConfig.type, options));
            });
            
            buttons.push(group);
        });
        
        return buttons;
    }
    
    function createClientCardContent(client) {
        const content = createElement('div');
        
        const title = createElement('h4', 'mb-1', client.name);
        const desc = createElement('p', 'text-secondary mb-0', client.description);
        
        content.appendChild(title);
        content.appendChild(desc);
        
        return content;
    }
    
    function generateClientHtml(client, isRecommended) {
        const config = window.APP_CONFIG;
        
        let downloadUrl = client.downloadUrl;
        if (!client.isAppStore && downloadUrl.includes('/clients/')) {
            downloadUrl = config.enableR2Download ? '/user' + downloadUrl : downloadUrl;
        }
        
        const subUrl = config.universalSubUrl + '/' + client.format;
        const importUrl = client.importUrl;
        
        const container = createElement('div', 'col-12');
        
        if (isRecommended) {
            const card = createElement('div', 'card');
            const cardBody = createElement('div', 'card-body');
            const flexContainer = createElement('div', 'd-flex flex-column flex-md-row align-items-center justify-content-between gap-3');
            
            const contentDiv = createClientCardContent(client);
            
            const buttonsContainer = createElement('div');
            const urls = { downloadUrl, subUrl, importUrl };
            const buttonGroups = createResponsiveButtonGroups(client, urls, true);
            buttonGroups.forEach(group => buttonsContainer.appendChild(group));
            
            flexContainer.appendChild(contentDiv);
            flexContainer.appendChild(buttonsContainer);
            cardBody.appendChild(flexContainer);
            card.appendChild(cardBody);
            container.appendChild(card);
        } else {
            const item = createElement('div', 'client-item d-flex flex-column flex-sm-row align-items-stretch align-items-sm-center justify-content-between p-3 border rounded gap-2');
            
            const contentDiv = createElement('div', 'flex-fill');
            const title = createElement('h5', 'mb-0', client.name);
            const desc = createElement('small', 'text-muted', client.description);
            contentDiv.appendChild(title);
            contentDiv.appendChild(desc);
            
            const urls = { downloadUrl, subUrl, importUrl };
            const buttonGroups = createResponsiveButtonGroups(client, urls, false);
            
            item.appendChild(contentDiv);
            buttonGroups.forEach(group => item.appendChild(group));
            
            container.appendChild(item);
        }
        
        return container.outerHTML;
    }
    
    function pickPreferredClients(os, clients) {
        const preferred = CONFIG.PREFERRED_CLIENTS[os] || CONFIG.PREFERRED_CLIENTS.Windows;
        const picked = preferred
            .map((name) => clients.find((c) => c.name === name))
            .filter(Boolean);
        return picked.length ? picked : clients.slice(0, 2);
    }

    function findClientByNames(clients, names) {
        for (let i = 0; i < names.length; i++) {
            const found = clients.find((c) => c.name === names[i]);
            if (found) return found;
        }
        return null;
    }

    function setQuickOpenLinks(os) {
        const clients = clientRecommendations[os] || clientRecommendations.Windows || [];
        const clashMi = findClientByNames(clients, ['ClashMi'])
            || findClientByNames(clientRecommendations.Windows || [], ['ClashMi'])
            || findClientByNames(clientRecommendations.Android || [], ['ClashMi'])
            || clients.find((c) => c.format === 'clash');

        const openClashMi = document.getElementById('sub-open-clashmi');
        if (openClashMi && clashMi && clashMi.importUrl) {
            openClashMi.href = clashMi.importUrl;
            openClashMi.title = 'Mở ' + clashMi.name;
        }

        const downloadClashMi = document.getElementById('onetap-download-clashmi');
        if (downloadClashMi && clashMi) {
            const config = window.APP_CONFIG;
            let downloadUrl = clashMi.downloadUrl;
            if (!clashMi.isAppStore && downloadUrl && downloadUrl.includes('/clients/')) {
                downloadUrl = config.enableR2Download ? '/user' + downloadUrl : downloadUrl;
            }
            if (downloadUrl) {
                downloadClashMi.href = downloadUrl;
                downloadClashMi.target = clashMi.isAppStore ? '_blank' : '_self';
            } else {
                downloadClashMi.classList.add('d-none');
            }
        } else if (downloadClashMi) {
            downloadClashMi.classList.add('d-none');
        }
    }

    function buildFormatClients(os) {
        const config = window.APP_CONFIG;
        const base = (config.universalSubUrl || '').replace(/\/$/, '');
        const clients = clientRecommendations[os] || clientRecommendations.Windows || [];
        const appName = config.appName || 'GoPass';

        const singClient = findClientByNames(clients, ['SFA', 'SFM', 'SFI'])
            || findClientByNames(clientRecommendations.Android || [], ['SFA'])
            || findClientByNames(clientRecommendations.macOS || [], ['SFM']);
        const hiddify = findClientByNames(clients, ['Hiddify'])
            || findClientByNames(clientRecommendations.Windows || [], ['Hiddify'])
            || clients.find((c) => c.format === 'hiddify');

        const singSub = base + '/singbox';
        const hiddifySub = base + '/hiddify';

        return [
            {
                name: 'Hiddify',
                description: 'Base64 share links (dự phòng)',
                format: 'hiddify',
                formatOnly: true,
                downloadUrl: hiddify?.downloadUrl || '',
                importUrl: hiddify?.importUrl
                    || ('hiddify://import/?url=' + encodeURIComponent(hiddifySub) + '&name=' + encodeURIComponent(appName)),
                isAppStore: !!hiddify?.isAppStore
            },
            {
                name: 'Sing-box',
                description: 'SFA / SFM — client sing-box chính thức',
                format: 'singbox',
                formatOnly: true,
                downloadUrl: singClient?.downloadUrl || '',
                importUrl: singClient?.importUrl
                    || ('sing-box://import-remote-profile?url=' + encodeURIComponent(singSub) + '#' + encodeURIComponent(appName)),
                isAppStore: !!singClient?.isAppStore
            }
        ];
    }

    function initClientSelector() {
        const os = detectOS();
        const detectedOs = document.getElementById('detected-os');
        if (detectedOs) detectedOs.textContent = os;

        setQuickOpenLinks(os);

        const allForOs = clientRecommendations[os] || clientRecommendations["Windows"] || [];
        const recommendations = pickPreferredClients(os, allForOs);
        const formatContainer = document.getElementById('format-clients');
        const recommendedContainer = document.getElementById('recommended-clients');

        if (formatContainer) {
            buildFormatClients(os).forEach(function(client) {
                formatContainer.insertAdjacentHTML('beforeend', generateClientHtml(client, true));
            });
        }

        if (recommendedContainer) {
            recommendations.forEach(function(client) {
                const clientHtml = generateClientHtml(client, true);
                recommendedContainer.insertAdjacentHTML('beforeend', clientHtml);
            });
        }

        const accordionContainer = document.getElementById('platform-accordion');

        if (accordionContainer) {
            Object.keys(clientRecommendations).forEach(function(platform) {
                const clients = clientRecommendations[platform];
                const platformId = 'platform-' + platform.toLowerCase();
                const icon = platformIcons[platform] || CONFIG.BUTTONS.download.icon.replace('ti-', 'ti-device-');

                const accordionHtml = `
                    <div class="accordion-item">
                        <h2 class="accordion-header">
                            <button class="accordion-button collapsed" type="button"
                                    data-bs-toggle="collapse" data-bs-target="#${platformId}">
                                <i class="ti ${icon} me-2"></i> ${platform}
                            </button>
                        </h2>
                        <div id="${platformId}" class="accordion-collapse collapse"
                             data-bs-parent="#platform-accordion">
                            <div class="accordion-body">
                                <div class="row g-3">
                                    ${clients.map(client => generateClientHtml(client, false)).join('')}
                                </div>
                            </div>
                        </div>
                    </div>`;

                accordionContainer.insertAdjacentHTML('beforeend', accordionHtml.trim());
            });
        }
    }

    function initClipboard() {
        if (typeof ClipboardJS === 'undefined') {
            console.warn('ClipboardJS chưa được tải');
            return;
        }

        const clipboard = new ClipboardJS('.copy');

        clipboard.on('success', function(e) {
            e.clearSelection();
            const originalText = e.trigger.innerHTML;
            const checkIcon = createIcon('ti-check');
            e.trigger.innerHTML = '';
            e.trigger.appendChild(checkIcon);
            e.trigger.appendChild(document.createTextNode(' ' + CONFIG.CLIPBOARD_SUCCESS_TEXT));
            setTimeout(function() {
                e.trigger.innerHTML = originalText;
            }, CONFIG.FEEDBACK_TIMEOUT);
        });

        clipboard.on('error', function(e) {
            console.error('Sao chép thất bại:', e.action);
            alert(CONFIG.CLIPBOARD_ERROR_TEXT);
        });
    }

    function initAdvancedCollapse() {
        const panel = document.getElementById('all-platforms');
        const toggle = document.querySelector('.gopass-advanced-toggle');
        if (!panel || !toggle) return;

        panel.addEventListener('show.bs.collapse', function (e) {
            if (e.target !== panel) return;
            toggle.setAttribute('aria-expanded', 'true');
            toggle.classList.add('is-open');
        });

        panel.addEventListener('hide.bs.collapse', function (e) {
            if (e.target !== panel) return;
            toggle.setAttribute('aria-expanded', 'false');
            toggle.classList.remove('is-open');
        });
    }

    document.addEventListener('DOMContentLoaded', function() {
        safeInit(initClientSelector, 'Bộ chọn ứng dụng khách');
        safeInit(initClipboard, 'Chức năng clipboard');
        safeInit(initAdvancedCollapse, 'Thu gọn app nâng cao');
    });
    {/literal}
    </script>

    {include file='user/footer.tpl'}
