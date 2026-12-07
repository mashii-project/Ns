<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Models\SupportTicket;
use App\Support\SupportDesk;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

class SupportController extends Controller
{
    private const MAX_OPEN = 3;
    private const TICKETS_PER_DAY = 5;

    public function index(Request $request): View
    {
        $tickets = SupportTicket::where('user_id', $request->user()->id)
            ->with(['messages.author:id,username'])
            ->orderByRaw("CASE WHEN status = 'closed' THEN 1 ELSE 0 END")
            ->orderByDesc('last_reply_at')
            ->limit(20)
            ->get();

        return view('site.support', [
            'tickets' => $tickets,
            'categories' => SupportTicket::CATEGORIES,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        \App\Support\AccountSecurity::checkGuard($request, 4);
        $user = $request->user();
        $data = $request->validate([
            'category' => ['required', Rule::in(array_keys(SupportTicket::CATEGORIES))],
            'subject' => ['required', 'string', 'min:4', 'max:120'],
            'message' => ['required', 'string', 'min:10', 'max:5000'],
        ], ['category.in' => 'Choose a category.', 'category.required' => 'Choose a category.']);

        if (SupportTicket::where('user_id', $user->id)->where('status', '!=', SupportTicket::STATUS_CLOSED)->count() >= self::MAX_OPEN) {
            throw ValidationException::withMessages(['subject' => 'You already have ' . self::MAX_OPEN . ' open tickets. Please wait for an answer or close one first.']);
        }

        $key = 'support-new:' . $user->id;
        if (RateLimiter::tooManyAttempts($key, self::TICKETS_PER_DAY)) {
            throw ValidationException::withMessages(['subject' => 'You have opened many tickets today. Please try again tomorrow.']);
        }
        RateLimiter::hit($key, 86400);

        $ticket = SupportDesk::open($user, $data['category'], trim($data['subject']), trim($data['message']));

        return redirect()->to(route('site.support') . '#ticket-' . $ticket->id)
            ->with('status', 'Ticket #' . $ticket->id . ' was sent. We will reply as soon as possible; you will also get an e-mail.');
    }

    private function ownTicket(Request $request, int $id): SupportTicket
    {
        return SupportTicket::where('id', $id)->where('user_id', $request->user()->id)->firstOrFail();
    }

    public function reply(Request $request, int $ticket): RedirectResponse
    {
        $ticket = $this->ownTicket($request, $ticket);
        $data = $request->validateWithBag('reply' . $ticket->id, ['message' => ['required', 'string', 'min:2', 'max:5000']]);

        if ($ticket->isClosed()) {
            throw ValidationException::withMessages(['message' => 'This ticket is closed. Open a new ticket if you need more help.'])->errorBag('reply' . $ticket->id);
        }

        $key = 'support-reply:' . $request->user()->id;
        if (RateLimiter::tooManyAttempts($key, 20)) {
            throw ValidationException::withMessages(['message' => 'Please slow down a little.'])->errorBag('reply' . $ticket->id);
        }
        RateLimiter::hit($key, 3600);

        SupportDesk::playerReply($ticket, $request->user(), trim($data['message']));

        return redirect()->to(route('site.support') . '#ticket-' . $ticket->id)->with('status', 'Your reply was sent.');
    }

    public function close(Request $request, int $ticket): RedirectResponse
    {
        $ticket = $this->ownTicket($request, $ticket);
        SupportDesk::close($ticket);

        return redirect()->to(route('site.support') . '#ticket-' . $ticket->id)->with('status', 'Ticket #' . $ticket->id . ' is closed. Thank you!');
    }
}
