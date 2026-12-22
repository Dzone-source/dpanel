{include file='user/header.tpl'}

{function name=product_price price=0}
    <div class="gopass-product-price">
        <span class="gopass-product-amount">{$price|format_vnd:0}</span>
        <span class="gopass-product-currency">VNĐ</span>
    </div>
{/function}

{function name=product_feature icon='' value='' label=''}
    <div class="gopass-product-feature">
        <div class="gopass-product-feature-icon">
            <i class="ti {$icon}"></i>
        </div>
        <div class="gopass-product-feature-text">
            <div class="gopass-product-feature-label">{$label}</div>
            <div class="gopass-product-feature-value">{$value}</div>
        </div>
    </div>
{/function}

{function name=product_buy_btn id=0 stock=0 is_current=false}
    {if $is_current}
        <a href="/user/order/create?product_id={$id}" class="btn btn-outline-primary w-100 gopass-product-buy">
            <i class="ti ti-refresh"></i>
            Mua thêm / Gia hạn
        </a>
    {elseif $stock == -1 || $stock > 0}
        <a href="/user/order/create?product_id={$id}" class="btn btn-primary w-100 gopass-product-buy">
            <i class="ti ti-shopping-cart"></i>
            Chọn gói này
        </a>
    {else}
        <button type="button" class="btn btn-secondary w-100 gopass-product-buy" disabled>
            Hết hàng
        </button>
    {/if}
{/function}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none text-white">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">Cửa hàng</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">Chọn gói phù hợp và kích hoạt ngay</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <section class="ds-card mb-4">
                <div class="d-flex align-items-center flex-wrap gap-3">
                    <div class="flex-fill">
                        <div class="ds-body ds-muted">Số dư ví</div>
                        <div class="ds-number">{$user->money|format_vnd:0}</div>
                    </div>
                    <a href="#" class="ds-btn ds-btn-out" data-bs-toggle="modal" data-bs-target="#topup">
                        <i class="ti ti-plus"></i> Nạp tiền
                    </a>
                </div>
            </section>
            <div class="gopass-shop">
                <ul class="nav gopass-shop-tabs" data-bs-toggle="tabs" role="tablist">
                    <li class="nav-item" role="presentation">
                        <a href="#tabp" class="gopass-shop-tab active" data-bs-toggle="tab" role="tab" aria-selected="true">
                            <i class="ti ti-package"></i>
                            <span>Thời gian + lưu lượng</span>
                        </a>
                    </li>
                    <li class="nav-item" role="presentation">
                        <a href="#bandwidth" class="gopass-shop-tab" data-bs-toggle="tab" role="tab" aria-selected="false">
                            <i class="ti ti-database"></i>
                            <span>Lưu lượng</span>
                        </a>
                    </li>
                    <li class="nav-item" role="presentation">
                        <a href="#time" class="gopass-shop-tab" data-bs-toggle="tab" role="tab" aria-selected="false">
                            <i class="ti ti-clock"></i>
                            <span>Thời gian</span>
                        </a>
                    </li>
                </ul>

                <div class="tab-content">
                    <div class="tab-pane active show" id="tabp" role="tabpanel">
                        {if $tabps|@count > 0}
                            <div class="row g-3 g-lg-4">
                                {foreach $tabps as $tabp}
                                    <div class="col-12 col-sm-6 col-xl-4 col-xxl-3">
                                        <article class="gopass-product-card">
                                            <div class="gopass-product-card-accent" aria-hidden="true"></div>
                                            <div class="gopass-product-card-body">
                                                {if $tabp->is_current}
                                                <span class="ds-pill ds-pill-go mb-2">Bạn đang dùng gói này</span>
                                                {/if}
                                                <div class="gopass-product-name">{$tabp->name}</div>
                                                {product_price price=$tabp->price_min}
                                                <div class="gopass-product-features">
                                                    {product_feature icon='ti-target' value=$tabp->tagline label='Công dụng'}
                                                    {if $tabp->has_options}
                                                        {product_feature icon='ti-calendar' value='Tùy chọn khi mua' label='Thời hạn'}
                                                    {else}
                                                        {product_feature icon='ti-calendar' value="`$tabp->content->class_time` ngày" label='Thời hạn'}
                                                    {/if}
                                                    {product_feature icon='ti-database' value="`$tabp->content->bandwidth` GB" label='Lưu lượng'}
                                                    {if $tabp->content->speed_limit == '0'}
                                                        {product_feature icon='ti-bolt' value='Không giới hạn' label='Tốc độ'}
                                                    {else}
                                                        {product_feature icon='ti-bolt' value="`$tabp->content->speed_limit` Mbps" label='Tốc độ'}
                                                    {/if}
                                                    {if $tabp->content->ip_limit == '0'}
                                                        {product_feature icon='ti-device-mobile' value='Không giới hạn' label='Thiết bị đồng thời'}
                                                    {else}
                                                        {product_feature icon='ti-device-mobile' value="`$tabp->content->ip_limit` thiết bị" label='Thiết bị đồng thời'}
                                                    {/if}
                                                </div>
                                                {product_buy_btn id=$tabp->id stock=$tabp->stock is_current=$tabp->is_current}
                                            </div>
                                        </article>
                                    </div>
                                {/foreach}
                            </div>
                        {else}
                            <div class="gopass-shop-empty">
                                <i class="ti ti-package-off"></i>
                                <p>Chưa có gói trong danh mục này</p>
                            </div>
                        {/if}
                    </div>

                    <div class="tab-pane" id="bandwidth" role="tabpanel">
                        {if $bandwidths|@count > 0}
                            <div class="row g-3 g-lg-4">
                                {foreach $bandwidths as $bandwidth}
                                    <div class="col-12 col-sm-6 col-xl-4 col-xxl-3">
                                        <article class="gopass-product-card">
                                            <div class="gopass-product-card-accent" aria-hidden="true"></div>
                                            <div class="gopass-product-card-body">
                                                {if $bandwidth->is_current}
                                                <span class="ds-pill ds-pill-go mb-2">Bạn đang dùng gói này</span>
                                                {/if}
                                                <div class="gopass-product-name">{$bandwidth->name}</div>
                                                <div class="gopass-product-tagline text-secondary small mb-2">{$bandwidth->tagline}</div>
                                                {product_price price=$bandwidth->price}
                                                <div class="gopass-product-features">
                                                    {product_feature icon='ti-database' value="`$bandwidth->content->bandwidth` GB" label='Lưu lượng khả dụng'}
                                                </div>
                                                {product_buy_btn id=$bandwidth->id stock=$bandwidth->stock is_current=$bandwidth->is_current}
                                            </div>
                                        </article>
                                    </div>
                                {/foreach}
                            </div>
                        {else}
                            <div class="gopass-shop-empty">
                                <i class="ti ti-database-off"></i>
                                <p>Chưa có gói trong danh mục này</p>
                            </div>
                        {/if}
                    </div>

                    <div class="tab-pane" id="time" role="tabpanel">
                        {if $times|@count > 0}
                            <div class="row g-3 g-lg-4">
                                {foreach $times as $time}
                                    <div class="col-12 col-sm-6 col-xl-4 col-xxl-3">
                                        <article class="gopass-product-card">
                                            <div class="gopass-product-card-accent" aria-hidden="true"></div>
                                            <div class="gopass-product-card-body">
                                                {if $time->is_current}
                                                <span class="ds-pill ds-pill-go mb-2">Bạn đang dùng gói này</span>
                                                {/if}
                                                <div class="gopass-product-name">{$time->name}</div>
                                                {product_price price=$time->price_min}
                                                <div class="gopass-product-features">
                                                    {product_feature icon='ti-target' value=$time->tagline label='Công dụng'}
                                                    {if $time->has_options}
                                                        {product_feature icon='ti-calendar' value='Tùy chọn khi mua' label='Thời hạn'}
                                                    {else}
                                                        {product_feature icon='ti-calendar' value="`$time->content->class_time` ngày" label='Thời hạn'}
                                                    {/if}
                                                    {if $time->content->speed_limit == '0'}
                                                        {product_feature icon='ti-bolt' value='Không giới hạn' label='Tốc độ'}
                                                    {else}
                                                        {product_feature icon='ti-bolt' value="`$time->content->speed_limit` Mbps" label='Tốc độ'}
                                                    {/if}
                                                    {if $time->content->ip_limit == '0'}
                                                        {product_feature icon='ti-device-mobile' value='Không giới hạn' label='Thiết bị đồng thời'}
                                                    {else}
                                                        {product_feature icon='ti-device-mobile' value="`$time->content->ip_limit` thiết bị" label='Thiết bị đồng thời'}
                                                    {/if}
                                                </div>
                                                {product_buy_btn id=$time->id stock=$time->stock is_current=$time->is_current}
                                            </div>
                                        </article>
                                    </div>
                                {/foreach}
                            </div>
                        {else}
                            <div class="gopass-shop-empty">
                                <i class="ti ti-clock-off"></i>
                                <p>Chưa có gói trong danh mục này</p>
                            </div>
                        {/if}
                    </div>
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

    {include file='user/footer.tpl'}
