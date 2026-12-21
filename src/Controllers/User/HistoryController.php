<?php

declare(strict_types=1);

namespace App\Controllers\User;

use App\Controllers\BaseController;
use App\Models\Invoice;
use App\Models\Order;
use App\Models\UserMoneyLog;
use App\Utils\Tools;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;

/**
 * "Lịch sử" — merges Đơn hàng + Hóa đơn + Ví into one list, per the
 * UserPortal design: a customer doesn't distinguish "order" from
 * "invoice", it's all just "a time I bought something".
 */
final class HistoryController extends BaseController
{
    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $user = $this->user;

        $orders = (new Order())->where('user_id', $user->id)->orderBy('id', 'desc')->get();

        foreach ($orders as $order) {
            $order->status_label = $order->status();
            $order->status_bucket = match ($order->status) {
                'activated', 'pending_activation' => 'paid',
                'cancelled', 'expired' => 'cancelled',
                default => 'pending',
            };
            $order->product_type_label = $order->productType();
            $order->create_time_label = Tools::toDateTime($order->create_time);
            $order->price_label = Tools::formatVnd((float) $order->price, 0);

            $order->pay_invoice_id = null;
            if ($order->status === 'pending_payment') {
                $invoice = (new Invoice())->where('order_id', $order->id)->first();
                if ($invoice !== null) {
                    $order->pay_invoice_id = $invoice->id;
                }
            }
        }

        $moneylogs = (new UserMoneyLog())->where('user_id', $user->id)->orderBy('id', 'desc')->limit(50)->get();

        foreach ($moneylogs as $moneylog) {
            $moneylog->create_time_label = Tools::toDateTime($moneylog->create_time);
            $moneylog->amount_label = Tools::formatVnd((float) $moneylog->amount, 0);
            $moneylog->is_credit = $moneylog->amount > 0;
        }

        return $response->write(
            $this->view()
                ->assign('orders', $orders)
                ->assign('moneylogs', $moneylogs)
                ->fetch('user/history.tpl')
        );
    }
}
