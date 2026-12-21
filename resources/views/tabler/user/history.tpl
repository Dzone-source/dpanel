{include file='user/header.tpl'}

<div class="gopass-main-inner" style="padding:var(--ds-space-6) var(--ds-space-6) var(--ds-space-8);max-width:720px;margin:0 auto;">

    <section class="ds-card">
        <div class="d-flex align-items-center flex-wrap gap-3">
            <div class="flex-fill">
                <div class="ds-body ds-muted">Số dư ví</div>
                <div class="ds-number">{$user->money|format_vnd:0}</div>
            </div>
            <a href="#" class="ds-btn ds-btn-brand" data-bs-toggle="modal" data-bs-target="#topup">
                <i class="ti ti-plus"></i> Nạp tiền
            </a>
            <a href="#" class="ds-btn ds-btn-ghost" data-bs-toggle="modal" data-bs-target="#apply-giftcard-dialog">
                <i class="ti ti-gift"></i> Nhập mã quà tặng
            </a>
        </div>
    </section>

    <section class="ds-card">
        <h2 class="ds-title">Các lần mua</h2>
        <div class="ds-chips mt-2 mb-3" id="history-filters">
            <button type="button" class="ds-chip" data-f="all" aria-pressed="true">Tất cả</button>
            <button type="button" class="ds-chip" data-f="paid" aria-pressed="false">Đã thanh toán</button>
            <button type="button" class="ds-chip" data-f="cancelled" aria-pressed="false">Đã hủy</button>
        </div>

        <div class="ds-list" id="history-orders">
            {foreach $orders as $order}
            <div class="ds-item" data-bucket="{$order->status_bucket}">
                <div class="ds-item-icon"><i class="ti ti-receipt"></i></div>
                <div class="ds-item-text">
                    <b>{$order->product_name|escape:'html'}</b>
                    <span class="ds-body ds-muted">Đơn #{$order->id} · {$order->create_time_label}</span>
                </div>
                <div class="ds-item-end">
                    <b>{$order->price_label}</b>
                    {if $order->status_bucket === 'paid'}
                        <span class="ds-pill ds-pill-go">Đã thanh toán</span>
                    {elseif $order->status_bucket === 'cancelled'}
                        <span class="ds-pill ds-pill-mute">{$order->status_label|escape:'html'}</span>
                    {else}
                        <span class="ds-pill ds-pill-warn">Chờ thanh toán</span>
                        {if $order->pay_invoice_id}
                            <a href="/user/invoice/{$order->pay_invoice_id}/view" class="ds-btn ds-btn-brand" style="min-height:36px;padding:4px 14px;font-size:14px;">
                                Thanh toán
                            </a>
                        {/if}
                    {/if}
                </div>
            </div>
            {foreachelse}
            <p class="ds-muted">Bạn chưa mua gói nào.</p>
            {/foreach}
        </div>
    </section>

    <details class="ds-acc">
        <summary>Biến động số dư ví</summary>
        <div class="ds-acc-body">
            <div class="ds-list">
                {foreach $moneylogs as $log}
                <div class="ds-item">
                    <div class="ds-item-text">
                        <b>{$log->remark|escape:'html'}</b>
                        <span class="ds-body ds-muted">{$log->create_time_label}</span>
                    </div>
                    <b style="color:{if $log->is_credit}var(--ds-go){else}var(--ds-ink){/if}">
                        {if $log->is_credit}+{/if}{$log->amount_label}
                    </b>
                </div>
                {foreachelse}
                <p class="ds-muted">Chưa có biến động số dư.</p>
                {/foreach}
            </div>
        </div>
    </details>
</div>

<div class="modal modal-blur fade" id="apply-giftcard-dialog" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Nhập mã quà tặng</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <input id="giftcard" type="text" class="form-control" placeholder="Nhập mã thẻ quà tặng">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn me-auto" data-bs-dismiss="modal">Hủy</button>
                <button id="apply-giftcard" class="btn btn-primary" data-bs-dismiss="modal"
                        hx-post="/user/giftcard" hx-swap="none"
                        hx-vals='js:{ giftcard: document.getElementById("giftcard").value }'>
                    Đổi
                </button>
            </div>
        </div>
    </div>
</div>

<div class="modal modal-blur fade" id="topup" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Nạp tiền vào ví</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <input id="topup_amount" type="number" step="10" class="form-control" placeholder="Nhập số tiền muốn nạp">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn me-auto" data-bs-dismiss="modal">Hủy</button>
                <button id="apply-topup" class="btn btn-primary gopass-busy-submit" type="button"
                        hx-post="/user/order/create" hx-swap="none"
                        hx-disabled-elt="this"
                        data-gopass-busy-text="Đang tạo đơn..."
                        data-gopass-keep-busy="1"
                        hx-vals='js:{
                            amount: document.getElementById("topup_amount").value,
                            type: "topup"
                        }'>
                    Nạp tiền
                </button>
            </div>
        </div>
    </div>
</div>

<script>
    (function () {
        var chips = document.querySelectorAll('#history-filters .ds-chip');
        var items = document.querySelectorAll('#history-orders .ds-item');
        chips.forEach(function (chip) {
            chip.addEventListener('click', function () {
                chips.forEach(function (c) { c.setAttribute('aria-pressed', String(c === chip)); });
                var f = chip.dataset.f;
                items.forEach(function (item) {
                    item.hidden = f !== 'all' && item.dataset.bucket !== f;
                });
            });
        });
    })();
</script>

{include file='user/footer.tpl'}
