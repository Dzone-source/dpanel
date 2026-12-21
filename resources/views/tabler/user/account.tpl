{include file='user/header.tpl'}

<div class="gopass-main-inner" style="padding:var(--ds-space-6) var(--ds-space-6) var(--ds-space-8);max-width:720px;margin:0 auto;">

    <section class="ds-card">
        <div class="d-flex align-items-center gap-3">
            <span class="ds-avatar" style="width:56px;height:56px;font-size:22px;background-image:url({$user->dice_bear});background-size:cover"></span>
            <div class="flex-fill">
                <h2 class="ds-title" style="margin:0">{$user->user_name|escape:'html'}</h2>
                <span class="ds-body ds-muted">Tham gia từ {$user->reg_date} · đã dùng tổng {$total_traffic_used}</span>
            </div>
        </div>
        <div class="ds-list" style="margin-top:var(--ds-space-3)">
            <div class="ds-item">
                <div class="ds-item-text"><span class="ds-body ds-muted">Tên hiển thị</span><b>{$user->user_name|escape:'html'}</b></div>
                <a href="/user/edit" class="ds-btn ds-btn-ghost">Sửa</a>
            </div>
            <div class="ds-item">
                <div class="ds-item-text"><span class="ds-body ds-muted">Email đăng nhập</span><b>{$user->email|escape:'html'}</b></div>
                <a href="/user/edit" class="ds-btn ds-btn-ghost">Sửa</a>
            </div>
            <div class="ds-item">
                <div class="ds-item-text"><span class="ds-body ds-muted">Mật khẩu</span><b>••••••••</b></div>
                <a href="/user/edit" class="ds-btn ds-btn-ghost">Đổi</a>
            </div>
        </div>
    </section>

    <section class="ds-card" id="invite">
        <h2 class="ds-title">Giới thiệu bạn bè</h2>
        <p class="ds-body ds-muted" style="margin:0 0 var(--ds-space-3)">
            Gửi link này cho bạn bè. Mỗi lần họ thanh toán, bạn nhận lại {$invite_reward_rate}% vào ví.
        </p>
        <div class="ds-field">
            <input readonly value="{$invite_url}" id="invite-url" aria-label="Link giới thiệu">
            <button type="button" class="ds-btn ds-btn-out copy" data-clipboard-target="#invite-url">Sao chép</button>
        </div>
        <p class="ds-body ds-muted" style="margin:var(--ds-space-3) 0 0">
            Đã nhận: <b style="color:var(--ds-ink)">{$paybacks_sum}</b> · {$invite_count} người đã đăng ký
        </p>
    </section>

    {if $logins|@count > 0}
    <section class="ds-card">
        <h2 class="ds-title">An toàn tài khoản</h2>
        <p class="ds-body ds-muted" style="margin:0 0 var(--ds-space-2)">Những lần đăng nhập gần đây. Thấy lạ? Đổi mật khẩu ngay.</p>
        <div class="ds-list">
            {foreach $logins as $login}
            <div class="ds-item">
                <div class="ds-item-icon"><i class="ti ti-map-pin"></i></div>
                <div class="ds-item-text">
                    <b>{$login->location|escape:'html'}</b>
                    <span class="ds-body ds-muted">{$login->datetime_label}</span>
                </div>
            </div>
            {/foreach}
        </div>
    </section>
    {/if}

    <section class="ds-card">
        <h2 class="ds-title">Cài đặt</h2>
        <div class="ds-list">
            <div class="ds-item">
                <div class="ds-item-text">
                    <b>Giao diện tối</b>
                    <span class="ds-body ds-muted">Dịu mắt khi dùng buổi tối</span>
                </div>
                <button type="button" class="ds-btn ds-btn-ghost"
                        hx-post="/user/switch_theme_mode"
                        hx-swap="none"
                        hx-vals='js:{ prefers_dark: window.matchMedia("(prefers-color-scheme: dark)").matches ? "1" : "0" }'>
                    {if $user->is_dark_mode == 1}Tắt{else}Bật{/if}
                </button>
            </div>
        </div>

        <details class="ds-acc" style="margin-top:var(--ds-space-3)">
            <summary>Nâng cao</summary>
            <div class="ds-acc-body">
                {if $node_summaries|@count > 0}
                <b>Máy chủ</b>
                <div class="ds-list" style="margin-bottom:var(--ds-space-3)">
                    {foreach $node_summaries as $node}
                    <div class="ds-item">
                        <div class="ds-item-text"><b>{$node.name|escape:'html'}</b><span class="ds-body ds-muted">Đã dùng {$node.bandwidth_used}</span></div>
                        {if $node.online}
                            <span class="ds-pill ds-pill-go">Hoạt động</span>
                        {else}
                            <span class="ds-pill ds-pill-mute">Ngoại tuyến</span>
                        {/if}
                    </div>
                    {/foreach}
                </div>
                {/if}
                <div class="ds-item">
                    <div class="ds-item-text"><b>Đăng nhập bằng khóa bảo mật</b><span class="ds-body ds-muted">Vân tay / Face ID (WebAuthn)</span></div>
                    <a href="/user/edit" class="ds-btn ds-btn-ghost">Thiết lập</a>
                </div>
                <div class="ds-item">
                    <div class="ds-item-text"><b>Liên kết Telegram, Slack, Discord</b></div>
                    <a href="/user/edit" class="ds-btn ds-btn-ghost">Liên kết</a>
                </div>
                <div class="ds-item">
                    <div class="ds-item-text"><b>Hệ số lưu lượng</b></div>
                    <a href="/user/rate" class="ds-btn ds-btn-ghost">Xem</a>
                </div>
                <div class="ds-item">
                    <div class="ds-item-text"><b>Quy tắc kiểm duyệt</b></div>
                    <a href="/user/detect" class="ds-btn ds-btn-ghost">Xem</a>
                </div>
                {if ($public_setting['display_docs']|default:false) &&
                (! ($public_setting['display_docs_only_for_paid_user']|default:false) || $user->class !== 0)}
                <div class="ds-item">
                    <div class="ds-item-text"><b>Tài liệu</b></div>
                    <a href="/user/docs" class="ds-btn ds-btn-ghost">Xem</a>
                </div>
                {/if}
            </div>
        </details>
    </section>

    <a href="/user/logout" class="ds-btn ds-btn-ghost ds-btn-big" style="color:var(--ds-brand)">Đăng xuất</a>
</div>

{include file='user/footer.tpl'}
