<?php

declare(strict_types=1);

namespace App\Controllers\User;

use App\Controllers\BaseController;
use App\Models\Ann;
use App\Models\Config;
use App\Models\Ticket;
use App\Services\Notification;
use App\Services\RateLimit;
use App\Utils\ResponseHelper;
use App\Utils\Tools;
use GuzzleHttp\Exception\GuzzleException;
use Psr\Http\Client\ClientExceptionInterface;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use Telegram\Bot\Exceptions\TelegramSDKException;
use function array_key_first;
use function json_encode;
use function time;

/**
 * "Hỗ trợ" — merges Thông báo (Ann) + Phiếu hỗ trợ (Ticket) + Zalo into one
 * page: Zalo first, a short static FAQ, then the user's own tickets.
 */
final class HelpController extends BaseController
{
    private const TOPICS = [
        'billing' => 'Thanh toán',
        'howto' => 'Không kết nối được',
        'account' => 'Việc khác',
    ];

    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $anns = (new Ann())->where('status', '>', 0)
            ->orderBy('status', 'desc')
            ->orderBy('sort')
            ->orderBy('date', 'desc')
            ->limit(10)
            ->get();

        $enableTicket = (bool) Config::obtain('enable_ticket');
        $tickets = [];

        if ($enableTicket) {
            $tickets = (new Ticket())->where('userid', $this->user->id)->orderBy('datetime', 'desc')->get();

            foreach ($tickets as $ticket) {
                $ticket->status_label = $ticket->status();
                $ticket->datetime_label = Tools::toDateTime((int) $ticket->datetime);
            }
        }

        return $response->write(
            $this->view()
                ->assign('anns', $anns)
                ->assign('enable_ticket', $enableTicket)
                ->assign('tickets', $tickets)
                ->assign('topics', self::TOPICS)
                ->assign('default_topic', array_key_first(self::TOPICS))
                ->fetch('user/help.tpl')
        );
    }

    /**
     * Simplified ticket compose: pick a topic chip + one description field.
     * The topic label doubles as the ticket title so the user never has to
     * come up with one themselves.
     *
     * @throws ClientExceptionInterface
     * @throws TelegramSDKException
     * @throws GuzzleException
     */
    public function createTicket(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $topic = $request->getParam('topic') ?? '';
        $comment = $request->getParam('comment') ?? '';

        if (! Config::obtain('enable_ticket') ||
            $this->user->is_shadow_banned ||
            ! (new RateLimit())->checkRateLimit('ticket', (string) $this->user->id) ||
            $comment === '' ||
            ! isset(self::TOPICS[$topic])
        ) {
            return ResponseHelper::error($response, 'Gửi yêu cầu thất bại');
        }

        $content = [
            [
                'comment_id' => 0,
                'commenter_type' => 'user',
                'commenter_name' => $this->user->user_name,
                'comment' => $this->antiXss->xss_clean($comment),
                'datetime' => time(),
            ],
        ];

        $ticket = new Ticket();
        $ticket->title = self::TOPICS[$topic];
        $ticket->content = json_encode($content);
        $ticket->userid = $this->user->id;
        $ticket->datetime = time();
        $ticket->status = 'open_wait_admin';
        $ticket->type = $topic;
        $ticket->save();

        if (Config::obtain('mail_ticket')) {
            Notification::notifyAdmin(
                $_ENV['appName'] . '- Phiếu hỗ trợ mới được mở',
                'Quản trị viên, có người đã mở phiếu hỗ trợ mới, vui lòng xử lý kịp thời.'
            );
        }

        return $response->withHeader('HX-Redirect', '/user/ticket/' . $ticket->id . '/view');
    }
}
