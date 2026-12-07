<?php

namespace App\Http\Controllers\Site;

use App\Game\Seasons\Audit;
use App\Game\Seasons\Kinds\Kind;
use App\Http\Controllers\Controller;
use App\Models\SeasonAudit;
use App\Models\SeasonEntry;
use App\Support\GameClock;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

/**
 * Season Check: how each ended season was checked before its rewards went out. Signed-in players
 * see their own report (points, what was found, rank and reward) and can appeal it.
 */
class SeasonCheckController extends Controller
{
    public function index(Request $request): View
    {
        $audits = SeasonAudit::orderByDesc('ended_at')->orderByDesc('id')->limit(9)->get();
        $mine = collect();
        if ($user = $request->user()) {
            $mine = Audit::entriesOf($user, $audits)->each(function (SeasonEntry $e) use ($audits) {
                $audit = $audits->firstWhere('id', $e->audit_id);
                $e->setRelation('audit', $audit);
                $e->expected = $e->rewards ?? ($e->final_rank !== null ? Kind::for($audit->kind)->rewards($audit, $e) : []);
            })->sortBy(fn ($e) => $audits->search(fn ($a) => $a->id === $e->audit_id))->values();   // newest season first
        }
        $standings = SeasonEntry::whereIn('audit_id', $audits->pluck('id'))->whereNotNull('final_rank')->where('final_rank', '<=', 30)
            ->orderBy('final_rank')->get(['audit_id', 'name', 'points', 'deducted', 'final_rank'])->groupBy('audit_id');

        return view('site.seasons.check', [
            'audits' => $audits,
            'mine' => $mine,
            'standings' => $standings,
            'units' => collect(Kind::ALL)->map(fn ($class) => (new $class())->unit()),
            'clock' => GameClock::forView(),
        ]);
    }

    public function appeal(Request $request, SeasonEntry $entry): RedirectResponse
    {
        $data = $request->validate(['message' => ['required', 'string', 'min:10', 'max:1000']]);
        Audit::appeal($entry, $request->user(), $data['message']);

        return redirect()->to(route('site.seasons') . '#report-' . $entry->id)->with('ok', 'Your appeal was sent. Staff answer it here.');
    }
}
