<?php

declare(strict_types=1);

namespace App\Controllers\User;

use App\Controllers\BaseController;
use App\Models\Config;
use App\Models\InviteCode;
use App\Models\LoginIp;
use App\Models\Payback;
use App\Services\Subscribe;
use App\Utils\Tools;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function str_replace;

/**
 * "Tài khoản" — merges Thông tin + Hồ sơ + Mời bạn + Máy chủ + Chế độ tối +
 * Đăng xuất. Sensitive flows that need verification codes (đổi email, đổi
 * mật khẩu) stay on the existing /user/edit page; this page links to them.
 */
final class AccountController extends BaseController
{
    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $user = $this->user;

        $code = (new InviteCode())->where('user_id', $user->id)->first()?->code;
        if ($code === null) {
            $code = (new InviteCode())->add($user->id);
        }
        $invite_url = $_ENV['baseUrl'] . '/auth/register?code=' . $code;
        $invite_reward_rate = Config::obtain('invite_reward_rate') * 100;
        $paybacks_sum = (new Payback())->where('ref_by', $user->id)->sum('ref_get') ?: 0;
        $invite_count = (new Payback())->where('ref_by', $user->id)->distinct('userid')->count('userid');

        $logins = [];
        if (Config::obtain('login_log')) {
            $logins = (new LoginIp())->where('userid', $user->id)
                ->where('type', '=', 0)->orderBy('datetime', 'desc')->take(5)->get();

            foreach ($logins as $login) {
                $login->datetime_label = Tools::toDateTime((int) $login->datetime);
                $login->location = Tools::getIpLocation($login->ip);
            }
        }

        $nodes = Subscribe::getUserNodes($user, true);
        $node_summaries = [];
        foreach ($nodes as $node) {
            $node_summaries[] = [
                'name' => $node->name,
                'online' => $node->getNodeOnlineStatus(),
                'bandwidth_used' => Tools::autoBytes($node->node_bandwidth),
            ];
        }

        return $response->write(
            $this->view()
                ->assign('invite_url', $invite_url)
                ->assign('invite_reward_rate', $invite_reward_rate)
                ->assign('paybacks_sum', Tools::formatVnd((float) $paybacks_sum, 0))
                ->assign('invite_count', $invite_count)
                ->assign('logins', $logins)
                ->assign('node_summaries', $node_summaries)
                ->assign('total_traffic_used', Tools::autoBytes((int) ($user->u + $user->d)))
                ->fetch('user/account.tpl')
        );
    }
}
