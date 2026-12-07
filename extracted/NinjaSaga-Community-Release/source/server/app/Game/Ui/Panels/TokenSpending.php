<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\Rewards;
use App\Game\Ui\Panel;
use Carbon\CarbonImmutable;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;

/**
 * Token Spending (Ninja Sage's IndependenceSpending; Anniversary has the same): while a season event
 * that has it runs, every token the account spends in the game counts, and 13 milestones (10 to
 * 50,000 tokens) each give a reward once per account and run. The milestones are Ninja Sage's own
 * (tools/ninjasage/port_events.py, ns/events.json "spending"); the tokens are counted from the
 * token ledger (App\Game\Support\Wallet writes every game debit there). Shown on Ninja Sage's
 * Welcome board laid out for 13 cards (client gj/ns/TokenSpending.swf).
 */
class TokenSpending extends Panel
{
    /**
     * The running season event with spending rewards: [key, name, start, end, milestones], or null.
     *
     * @return array{key: string, name: string, start: CarbonImmutable, end: ?CarbonImmutable, milestones: list<array{req: int, rewards: list<string>}>}|null
     */
    public static function event(): ?array
    {
        foreach (array_keys((array) config('gjui.panels')) as $key) {
            if (!str_starts_with((string) $key, 'ev_')) {
                continue;
            }
            $list = SeasonEvent::ns((string) $key)['spending'] ?? [];
            $run = $list ? Calendar::run('gj.' . $key) : null;
            if ($run) {
                return ['key' => (string) $key, 'name' => (string) $run['name'], 'start' => $run['start'], 'end' => $run['end'], 'milestones' => $list];
            }
        }

        return null;
    }

    /** Tokens the account spent in the game in a time window (refunds taken back off). */
    public static function spent(int $userId, CarbonImmutable $from, ?CarbonImmutable $to = null): int
    {
        $tz = (string) config('app.timezone');
        $rows = DB::table('token_ledger')->where('user_id', $userId)->where('reason', 'like', 'game:%')
            ->where('created_at', '>=', $from->setTimezone($tz)->format('Y-m-d H:i:s'))
            ->when($to, fn ($q) => $q->where('created_at', '<', $to->setTimezone($tz)->format('Y-m-d H:i:s')));
        $paid = -(int) (clone $rows)->where('delta', '<', 0)->sum('delta');
        $back = (int) (clone $rows)->where('delta', '>', 0)->where('note', 'like', '% refund')->sum('delta');

        return max(0, $paid - $back);
    }

    private static function run(array $ev): string
    {
        return $ev['key'] . '@' . $ev['start']->toDateString();
    }

    /** @return list<int> requirements this account already took in this run */
    private function claimed(array $ev): array
    {
        return DB::table('spending_claims')->where('user_id', $this->user->id)->where('run', self::run($ev))
            ->pluck('requirement')->map(fn ($r) => (int) $r)->all();
    }

    public function title(): string
    {
        return 'Token Spending';
    }

    public function available(): bool
    {
        return self::event() !== null;
    }

    public function hubCard(): ?array
    {
        $ev = self::event();
        if (!$ev) {
            return null;
        }
        $top = end($ev['milestones'])['rewards'] ?? [];

        return $this->card($top, $this->title(), 'Spend tokens during the ' . $ev['name'] . ' for 13 extra rewards.', $this->button('Open', '@open', $this->key));
    }

    public function view(string $tab): array
    {
        $ev = self::event();
        if (!$ev) {
            throw new GameError('Token Spending opens with its event.');
        }
        $spent = self::spent((int) $this->user->id, $ev['start'], $ev['end']);
        $claimed = $this->claimed($ev);
        $rows = [];
        foreach ($ev['milestones'] as $m) {
            $req = (int) $m['req'];
            $rows[] = [
                'req' => $req,
                'items' => $this->icons($m['rewards']),
                'claimed' => in_array($req, $claimed, true),
                'ready' => $spent >= $req && !in_array($req, $claimed, true),
                'owned' => (bool) array_filter($m['rewards'], fn ($r) => $this->owns((string) $r)),
            ];
        }
        $ns = ['event' => $ev['name'], 'spent' => $spent, 'end' => $ev['end'] ? $ev['end']->toIso8601String() : '', 'rows' => $rows];

        if ($tab === 'ns') {
            return ['ns' => $ns];
        }

        return [
            'info' => 'Spend tokens during the ' . $ev['name'] . ': you spent ' . number_format($spent) . '.',
            'cards' => array_map(fn (array $r) => $this->card(array_column($r['items'], 'code'), number_format($r['req']) . ' tokens', '',
                $r['ready'] ? $this->button('Claim', 'claim', (string) $r['req']) : null, $r['claimed'] ? 'done' : ''), $rows),
            'actions' => [],
        ];
    }

    public function act(string $action, string $arg): array
    {
        $ev = self::event();
        if ($action !== 'claim' || !ctype_digit($arg) || !$ev) {
            throw new GameError($ev ? 'Invalid request.' : 'Token Spending has ended.');
        }
        $req = (int) $arg;
        $milestone = collect($ev['milestones'])->firstWhere('req', $req) ?? throw new GameError('Invalid request.');
        if (self::spent((int) $this->user->id, $ev['start'], $ev['end']) < $req) {
            throw new GameError('Spend ' . number_format($req) . ' tokens during the event to claim this reward.');
        }

        try {
            return DB::transaction(function () use ($ev, $req, $milestone) {
                DB::table('spending_claims')->insert([
                    'user_id' => $this->user->id, 'run' => self::run($ev), 'requirement' => $req,
                    'character_id' => $this->c->id, 'created_at' => now(),
                ]);

                return ['granted' => Rewards::grant($this->c, $milestone['rewards'], 'spending.' . $ev['key'] . '.' . $req)];
            });
        } catch (UniqueConstraintViolationException) {
            throw new GameError('You have already claimed this reward.');
        }
    }
}
