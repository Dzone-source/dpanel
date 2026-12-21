{include file='user/header.tpl'}

<div class="gopass-main-inner" style="padding:var(--ds-space-6) var(--ds-space-6) var(--ds-space-8);max-width:720px;margin:0 auto;">

    <section class="ds-card" style="background:var(--ds-warn-soft);border-color:transparent;">
        <div class="d-flex align-items-center flex-wrap gap-3">
            <div class="flex-fill" style="min-width:200px;">
                <h2 class="ds-title">Nhắn Zalo — nhanh nhất</h2>
                <p class="ds-muted" style="margin:0">Thường trả lời trong vài phút, từ 8h đến 22h.</p>
            </div>
            <a class="ds-btn ds-btn-dark" href="https://zalo.me/0796969444" target="_blank" rel="noopener noreferrer">
                <i class="ti ti-brand-whatsapp"></i> Mở Zalo
            </a>
        </div>
    </section>

    <h2 class="ds-title" style="margin:var(--ds-space-6) 0 var(--ds-space-2)">Câu hỏi thường gặp</h2>
    <div class="ds-list" style="display:grid;gap:var(--ds-space-2)">
        <details class="ds-acc" open>
            <summary>Cài và bật kết nối thế nào?</summary>
            <div class="ds-acc-body">
                <ol style="margin:0 0 var(--ds-space-3);padding-left:20px;color:var(--ds-ink-muted)">
                    <li>Vào <b>Trang chủ</b>, làm theo khung "Kết nối trong 2 bước".</li>
                    <li>App ClashMi mở ra: bấm dấu <b>✓</b> ở góc trên để lưu.</li>
                    <li>Về màn hình chính của app, gạt <b>công tắc</b> sang bật.</li>
                    <li>Thấy chữ <b>Connected</b> là xong.</li>
                </ol>
                <a href="/user" class="ds-btn ds-btn-out">Đi tới Trang chủ</a>
            </div>
        </details>
        <details class="ds-acc">
            <summary>Máy hỏi "Mở bằng ứng dụng nào?"</summary>
            <div class="ds-acc-body ds-muted">Chọn <b>ClashMi</b> và tick "Luôn dùng ứng dụng này" để lần sau không bị hỏi lại.</div>
        </details>
        <details class="ds-acc">
            <summary>Mạng chậm thì làm sao?</summary>
            <div class="ds-acc-body ds-muted">Trong app, bấm dòng <b>Proxy</b> rồi chọn một máy chủ khác. Để mặc định thường là chạy tốt.</div>
        </details>
        <details class="ds-acc">
            <summary>Báo lỗi hoặc hết hạn?</summary>
            <div class="ds-acc-body ds-muted">Vào Trang chủ, bấm lại nút xanh <b>Kết nối ngay</b>. Không cần xoá gói cũ trong app.</div>
        </details>
    </div>

    {if $anns|@count > 0}
    <h2 class="ds-title" style="margin:var(--ds-space-6) 0 var(--ds-space-2)">Thông báo</h2>
    <section class="ds-card">
        <div class="ds-list">
            {foreach $anns as $ann}
            <div class="ds-item">
                <div class="ds-item-icon"><i class="ti ti-speakerphone"></i></div>
                <div class="ds-item-text">
                    {$ann->content}
                    <span class="ds-body ds-muted">{$ann->date}</span>
                </div>
            </div>
            {/foreach}
        </div>
    </section>
    {/if}

    {if $enable_ticket}
    <section class="ds-card" style="margin-top:var(--ds-space-6)">
        <div class="d-flex align-items-center justify-content-between flex-wrap gap-2">
            <div>
                <h2 class="ds-title">Yêu cầu hỗ trợ của bạn</h2>
                <p class="ds-body ds-muted" style="margin:0">Dùng khi cần gửi ảnh chuyển khoản, hoá đơn.</p>
            </div>
            <button type="button" class="ds-btn ds-btn-brand" id="new-ticket-toggle">Gửi yêu cầu mới</button>
        </div>

        <form id="new-ticket-form" hidden style="margin-top:var(--ds-space-4);display:grid;gap:var(--ds-space-3)"
              hx-post="/user/help/ticket" hx-swap="none" hx-disabled-elt="#new-ticket-submit"
              class="gopass-busy-submit" data-gopass-keep-busy="1">
            <div>
                <b>Bạn cần giúp về việc gì?</b>
                <div class="ds-chips" style="margin-top:var(--ds-space-2)" id="ticket-topics">
                    {foreach $topics as $key => $label}
                    <button type="button" class="ds-chip" data-topic="{$key}" aria-pressed="{if $key === $default_topic}true{else}false{/if}">{$label}</button>
                    {/foreach}
                </div>
                <input type="hidden" name="topic" id="ticket-topic-value" value="{$default_topic}">
            </div>
            <label>
                <b>Mô tả ngắn</b>
                <textarea name="comment" placeholder="Ví dụ: Mình đã chuyển khoản cho đơn #89 lúc 9h sáng"></textarea>
            </label>
            <button type="submit" id="new-ticket-submit" class="ds-btn ds-btn-go ds-btn-big">Gửi yêu cầu</button>
        </form>

        <div class="ds-list" style="margin-top:var(--ds-space-3)">
            {foreach $tickets as $ticket}
            <div class="ds-item">
                <div class="ds-item-icon"><i class="ti ti-ticket"></i></div>
                <div class="ds-item-text">
                    <b>{$ticket->title|escape:'html'}</b>
                    <span class="ds-body ds-muted">{$ticket->datetime_label}</span>
                </div>
                <div class="ds-item-end">
                    <span class="ds-pill ds-pill-mute">{$ticket->status_label}</span>
                    <a href="/user/ticket/{$ticket->id}/view" class="ds-btn ds-btn-ghost" style="min-height:36px;padding:4px 14px;font-size:14px;">Xem</a>
                </div>
            </div>
            {foreachelse}
            <p class="ds-muted">Bạn chưa gửi yêu cầu nào.</p>
            {/foreach}
        </div>
    </section>
    {/if}
</div>

<script>
    (function () {
        var toggle = document.getElementById('new-ticket-toggle');
        var form = document.getElementById('new-ticket-form');
        if (toggle && form) {
            toggle.addEventListener('click', function () {
                form.hidden = !form.hidden;
            });
        }

        var chips = document.querySelectorAll('#ticket-topics .ds-chip');
        var topicValue = document.getElementById('ticket-topic-value');
        chips.forEach(function (chip) {
            chip.addEventListener('click', function () {
                chips.forEach(function (c) { c.setAttribute('aria-pressed', String(c === chip)); });
                if (topicValue) topicValue.value = chip.dataset.topic;
            });
        });
    })();
</script>

{include file='user/footer.tpl'}
