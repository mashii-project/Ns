<?php

/*
| Seasonal Pass (App\Game\Pass\SeasonPass): one pass a season, 50 tiers, three tracks (Free, Emblem,
| Emblem+). When a season runs is the Event Calendar's "pass.<season>" event (config/events.php);
| everything else is here. Design: docs/plan/B5-SEASON-PASS.md.
*/

return [
    'tiers' => 50,
    'tier_xp' => 1000,

    // Pass XP a won battle gives (BattleAudit::check passed), by kind; missions by grade
    'xp' => [
        'mission' => ['D' => 20, 'C' => 30, 'B' => 40, 'A' => 60, 'S' => 80, 'E' => 60, '' => 30],
        'boss' => 80,        // Hunting House, Eudemon Garden, event, Dragon Hunt, Monster Hunter, crew, S-missions
        'arena_win' => 100,
        'arena_lose' => 40,
        'login' => 150,      // the first pass XP of a game day
    ],
    'daily_cap' => 2000,     // battles and the daily login; weekly challenges are outside it

    // three challenges a week (Monday to Sunday, game time), each pays once
    'weekly' => [
        'missions' => ['label' => 'Win 25 missions', 'need' => 25, 'xp' => 1500],
        'arena' => ['label' => 'Play 10 Arena battles', 'need' => 10, 'xp' => 1500],
        'boss' => ['label' => 'Win 5 boss battles', 'need' => 5, 'xp' => 1500],
    ],

    // Emblem+ of one season (the Store package "pass.plus.<season>", $5, Ninja Emblem players only):
    // opens the Emblem+ track of that pass

    // what a season's rewards are made of: names matching its theme are picked first
    'seasons' => [
        'winter' => ['name' => 'Winter Pass', 'theme' => '/christmas|xmas|santa|\bsnow|reindeer|winter|frozen|\bfrost|\bice\b|glacier|\byuki|blizzard|penguin|gingerbread/i'],
        'spring' => ['name' => 'Spring Pass', 'theme' => '/sakura|cherry|blossom|flower|\bspring|bunny|rabbit|\begg\b|easter|petal|butterfly|bloom|garden/i'],
        'summer' => ['name' => 'Summer Pass', 'theme' => '/summer|beach|\bsurf|swim|shark|tropical|coconut|\bsun\b|\bwaves?\b|ocean|\bsea\b|island/i'],
        'autumn' => ['name' => 'Autumn Pass', 'theme' => '/autumn|maple|harvest|pumpkin|halloween|\bleaf|\bmoon\b|\bfox\b|witch|ghost|spooky/i'],
    ],
];
