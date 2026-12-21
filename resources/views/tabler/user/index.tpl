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
                    <section class="ds-card">
                        <div class="d-flex flex-column flex-md-row gap-4">
                            <div class="flex-fill">
                                {if $plan_card.cta}
                                    <span class="ds-pill ds-pill-mute">Chưa kích hoạt</span>
                                {else}
                                    <span class="ds-pill ds-pill-go">Gói đang hoạt động</span>
                                {/if}
                                <h2 class="ds-title" style="margin-top:10px">{$plan_card.value}</h2>
                                {if $plan_card.subvalue ne ''}
                                <p class="ds-body ds-muted" style="margin:2px 0 var(--ds-space-4)">{$plan_card.subvalue}</p>
                                {/if}
                                <div class="d-flex align-items-center flex-wrap gap-3">
                                    {if $plan_card.cta}
                                    <a href="{$plan_card.action_url}" class="ds-btn ds-btn-brand">
                                        <i class="ti ti-shopping-cart"></i> {$plan_card.cta_label}
                                    </a>
                                    {elseif $plan_card.buy_new}
                                    <a href="{$plan_card.action_url}" class="ds-btn ds-btn-brand">
                                        <i class="ti ti-shopping-cart"></i> {$plan_card.buy_new_label}
                                    </a>
                                    {/if}
                                    <a href="{$device_info.action_url}" class="ds-body ds-muted" style="text-decoration:none">
                                        <i class="ti ti-devices"></i>
                                        {$device_info.title}: <strong id="live-online-devices" data-live="online-devices" style="color:var(--ds-ink)">{$device_info.value}</strong>
                                    </a>
                                </div>
                            </div>
                            {if $user->transfer_enable > 0}
                            <div style="min-width:0;flex:0 0 auto;width:100%;max-width:280px">
                                <div class="ds-number">{$user->unusedTraffic()} <small class="ds-body ds-muted" style="font-weight:600">còn lại</small></div>
                                {assign var=last_pct value=$user->lastUsedTrafficPercent()}
                                {assign var=today_pct value=$user->todayUsedTrafficPercent()}
                                <div class="ds-bar" style="margin:12px 0 8px" role="img" aria-label="Tiến độ lưu lượng còn lại">
                                    <i style="width:{$user->unusedTrafficPercent()}%"></i>
                                </div>
                                <div class="d-flex justify-content-between ds-body ds-muted">
                                    <span>Đã dùng {$user->usedTraffic()} / {$user->enableTraffic()}</span>
                                    <span>Hôm nay: {$user->todayUsedTraffic()}</span>
                                </div>
                            </div>
                            {/if}
                        </div>
                    </section>
                </div>

                <div class="col-lg-6 col-sm-12">
                    <div class="card">
                        <div class="card-header gopass-quick-header">
                            <h3 class="card-title">Kết nối trong 2 bước</h3>
                        </div>
                        <div class="card-body">
                            <div class="mb-4">
                                <p class="ds-body ds-muted" style="margin:-4px 0 var(--ds-space-4)">
                                    Làm lần lượt từ trên xuống. Mất khoảng 2 phút.
                                </p>

                                <p style="font-weight:600;margin-bottom:var(--ds-space-2)">Bạn đang dùng máy nào?</p>
                                <div class="d-flex gap-2 mb-4" id="qs-os-tabs" role="group" aria-label="Chọn loại máy">
                                    <button type="button" class="ds-chip flex-fill" data-os="Android" aria-pressed="false">Android</button>
                                    <button type="button" class="ds-chip flex-fill" data-os="iOS" aria-pressed="false">iPhone</button>
                                    <button type="button" class="ds-chip flex-fill" data-os="Windows" aria-pressed="false">Máy tính</button>
                                </div>

                                <ol class="ds-steps">
                                    <li class="ds-step is-now" id="qs-step1">
                                        <span class="ds-step-num">1</span>
                                        <div>
                                            <h3 class="ds-step-title">Cài ứng dụng ClashMi</h3>
                                            <p>Chỉ cần làm 1 lần. Đã có ClashMi trong máy thì bấm "Tôi đã có app".</p>
                                            <div class="ds-acts">
                                                <a href="#" id="onetap-download-clashmi" class="ds-btn ds-btn-out" rel="noopener">
                                                    <i class="ti ti-download"></i> Tải ClashMi
                                                </a>
                                                <button type="button" id="qs-have-app" class="ds-btn ds-btn-ghost">Tôi đã có app</button>
                                            </div>
                                        </div>
                                    </li>
                                    <li class="ds-step is-locked" id="qs-step2">
                                        <span class="ds-step-num">2</span>
                                        <div>
                                            <h3 class="ds-step-title">Bấm nút xanh để thêm gói vào app</h3>
                                            <p>App sẽ tự mở và tự thêm gói. Bạn không cần gõ gì.</p>
                                            <a href="#" id="sub-open-clashmi" class="ds-btn ds-btn-go ds-btn-big" rel="noopener">
                                                <i class="ti ti-rocket"></i> Kết nối ngay
                                            </a>
                                            <div class="ds-note" id="qs-after" style="display:none;margin-top:var(--ds-space-3)">
                                                <div class="ds-note-body">
                                                    <strong>Gần xong rồi!</strong>
                                                    Trong app ClashMi, bấm "Thêm" nếu được hỏi, rồi gạt công tắc kết nối sang bật. Thấy chữ "Đã kết nối" là dùng được.
                                                </div>
                                            </div>
                                        </div>
                                    </li>
                                </ol>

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

                {if $public_setting['traffic_log']}
                <div class="col-lg-6 col-sm-12">
                    <div class="card mb-0">
                        <div class="card-body">
                            <h3 class="card-title">Lưu lượng theo giờ</h3>
                            <div id="traffic-log"></div>
                        </div>
                    </div>
                </div>
                {/if}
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
                {if $ann !== null}
                <div class="col-lg-6 col-sm-12">
                    <section class="ds-card">
                        <h2 class="ds-title">
                            Thông báo
                            <span class="ds-body ds-muted" style="font-weight:400">{$ann->date}</span>
                        </h2>
                        <p class="ds-body ds-muted" style="margin:var(--ds-space-2) 0 0">{$ann->content}</p>
                    </section>
                </div>
                {/if}
                <div class="col-lg-6 col-sm-12">
                    <section class="ds-card">
                        <h2 class="ds-title">Cần giúp?</h2>
                        <p class="ds-body ds-muted" style="margin:var(--ds-space-2) 0 var(--ds-space-3)">Nhắn Zalo, bên mình cài giúp miễn phí.</p>
                        <a href="/user/help" class="ds-btn ds-btn-dark">
                            <i class="ti ti-lifebuoy"></i> Đi tới Hỗ trợ
                        </a>
                    </section>
                </div>
                <div class="col-lg-6 col-sm-12">
                    <section class="ds-card">
                        <h2 class="ds-title">Giới thiệu bạn bè</h2>
                        <p class="ds-body ds-muted" style="margin:var(--ds-space-2) 0 var(--ds-space-3)">Bạn bè mua gói, bạn nhận lại phần trăm vào ví.</p>
                        <a href="/user/account#invite" class="ds-btn ds-btn-ghost">
                            <i class="ti ti-gift"></i> Lấy link giới thiệu
                        </a>
                    </section>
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

    function initQuickSetup() {
        const tabs = document.querySelectorAll('#qs-os-tabs .ds-chip');
        const step1 = document.getElementById('qs-step1');
        const step2 = document.getElementById('qs-step2');
        const haveAppBtn = document.getElementById('qs-have-app');
        const downloadBtn = document.getElementById('onetap-download-clashmi');
        const goBtn = document.getElementById('sub-open-clashmi');
        const afterNote = document.getElementById('qs-after');

        if (!tabs.length) {
            return;
        }

        function selectOs(os) {
            tabs.forEach(function (t) {
                t.setAttribute('aria-pressed', String(t.dataset.os === os));
            });
            setQuickOpenLinks(os);
        }

        tabs.forEach(function (t) {
            t.addEventListener('click', function () {
                selectOs(t.dataset.os);
            });
        });

        const guessed = detectOS();
        selectOs(guessed === 'Android' || guessed === 'iOS' ? guessed : 'Windows');

        function markStep1Done() {
            if (!step1 || step1.classList.contains('is-done')) {
                return;
            }
            step1.classList.remove('is-now');
            step1.classList.add('is-done');
            if (step2) {
                step2.classList.remove('is-locked');
                step2.classList.add('is-now');
            }
        }

        if (haveAppBtn) {
            haveAppBtn.addEventListener('click', markStep1Done);
        }
        if (downloadBtn) {
            downloadBtn.addEventListener('click', markStep1Done);
        }
        if (goBtn) {
            goBtn.addEventListener('click', function (e) {
                if (step2 && step2.classList.contains('is-locked')) {
                    e.preventDefault();
                    return;
                }
                if (afterNote) {
                    afterNote.style.display = '';
                }
            });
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
        safeInit(initQuickSetup, 'Kết nối trong 2 bước');
        safeInit(initClientSelector, 'Bộ chọn ứng dụng khách');
        safeInit(initClipboard, 'Chức năng clipboard');
        safeInit(initAdvancedCollapse, 'Thu gọn app nâng cao');
    });
    {/literal}
    </script>

    {include file='user/footer.tpl'}
