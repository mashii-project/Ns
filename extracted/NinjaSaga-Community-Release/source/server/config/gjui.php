<?php

/*
| Windows of the patched client drawn from server data (App\Game\Ui, GjUi.* AMF calls).
| Every one runs by itself: prizes and offers rotate every week from the items ported from
| Ninja Sage (App\Game\Support\NsPools); nothing has to be set in the admin panel.
| Reward ids as everywhere: gold5000 token20 xp2500 tp5 item500_5 set20202 skill101 pet12.
*/

return [

    // key => panel class. Order = order of the cards in the Events window.
    'panels' => [
        'hub' => App\Game\Ui\Panels\EventHub::class,
        'welcome' => App\Game\Ui\Panels\WelcomeLogin::class,
        'gacha' => App\Game\Ui\Panels\DailyGacha::class,
        'giveaway' => App\Game\Ui\Panels\Giveaway::class,
        'exotic' => App\Game\Ui\Panels\ExoticPackages::class,
        'market' => App\Game\Ui\Panels\JutsuMarket::class,
        'spin' => App\Game\Ui\Panels\MissionSpin::class,
        'league' => App\Game\Ui\Panels\ArenaLeague::class,
        'dragon_hunt' => App\Game\Ui\Panels\DragonHunt::class,
        'dragon_gacha' => App\Game\Ui\Panels\DragonGacha::class,
        'justice' => App\Game\Ui\Panels\JusticeBadge::class,
        'monster' => App\Game\Ui\Panels\MonsterHunter::class,
        'divine' => App\Game\Ui\Panels\DivineTree::class,
        'contest' => App\Game\Ui\Panels\ContestShop::class,
        'chunin' => App\Game\Ui\Panels\ChuninPackages::class,
        'packages' => App\Game\Ui\Panels\NsPackages::class,
        'fame' => App\Game\Ui\Panels\WallOfFame::class,
        'encyclopedia' => App\Game\Ui\Panels\Encyclopedia::class,   // Event Menu > Main Features (Ninja Sage's village building)
        'redeem' => App\Game\Ui\Panels\RedeemTicket::class,   // Event Menu > Main Features (Ninja Sage's Recharge screen button)
        'arenastat' => App\Game\Ui\Panels\ArenaStatistic::class,   // Event Menu > Main Features (Ninja Sage's Arena village "Profile")
        'arenapreset' => App\Game\Ui\Panels\ArenaPreset::class,   // Event Menu > Main Features (Ninja Sage's Arena village "Preset")
        'petvilla' => App\Game\Ui\Panels\PetVilla::class,   // Pet Centre: Pet Villa (Panel.show "pet_hotel")
        'petcombo' => App\Game\Ui\Panels\PetCombination::class,   // Pet Centre: Pet Combination (MapBase petCombineBtn)
        'blacksmith' => App\Game\Ui\Panels\Blacksmith::class,   // Blacksmith House (Materials Market button, Panel.show "blacksmith")
        'crew' => App\Game\Ui\Panels\Crew::class,   // the Crew building: Ninja Sage's crew screens (docs/ninja-sage-port/CREW.md)
        'trade' => App\Game\Ui\Panels\Market::class,   // the Market building: Trade Item, Trading List, My Transaction, Bank (Panel.show "Panel_*"); "market" is the Limited Store
        'spending' => App\Game\Ui\Panels\TokenSpending::class,
        'pass' => App\Game\Ui\Panels\SeasonPassPanel::class,   // the Seasonal Pass (its own screen, SeasonPass.* calls)
        'ev_newyear' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_valentine' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_kaiju' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_yinyang' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_underworld' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_kyunoki' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_summer' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_independence' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_halloween' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_thanksgiving' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_christmas' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_easter' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_anniversary' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_wmg' => App\Game\Ui\Panels\SeasonEvent::class,
        'ev_ramadhan' => App\Game\Ui\Panels\SeasonEvent::class,
        'gacha_halloween' => App\Game\Ui\Panels\DailyGacha::class,
        'gacha_christmas' => App\Game\Ui\Panels\DailyGacha::class,
        'gacha_summer' => App\Game\Ui\Panels\DailyGacha::class,
        'gacha_valentine' => App\Game\Ui\Panels\DailyGacha::class,
        'gacha_easter' => App\Game\Ui\Panels\DailyGacha::class,
        'gacha_anniversary' => App\Game\Ui\Panels\DailyGacha::class,
        // packages of 3.3 event screens whose popup no archive kept (config packages.windows)
        'pkg_mothersday' => App\Game\Ui\Panels\EventPackages::class,
        'pkg_soccer' => App\Game\Ui\Panels\EventPackages::class,
        // the Anniversary Festival's extras of Ninja Sage, whose own screens no file kept: its set
        // packages and its lucky bags, both over the Anniversary menu
        'pkg_anniversary' => App\Game\Ui\Panels\EventPackages::class,
        'fukubukuro' => App\Game\Ui\Panels\Fukubukuro::class,
    ],

    // Welcome Login (Ninja Sage WelcomeLogin): new accounts collect a gift on each of their first
    // seven login days, within window_days of signing up.
    'welcome' => [
        'window_days' => 30,
        'days' => [
            ['gold20000'],
            ['item500_5'],
            ['token20'],
            ['item509_5', 'gold30000'],
            ['item500_10', 'gold50000'],
            ['token50'],
            ['set20202'],   // Ninja Assassin Clothing (the character's gender)
        ],
    ],

    // Daily Gacha (Ninja Sage DailyGacha): token spins, free spins every day, a new prize pool
    // every week (grand: costumes with their hair and jutsu; rare: weapons, back items,
    // accessories; common: the list below), bonus prizes for the week's spins.
    'gacha' => [
        'event' => 'gj.gacha',
        // Ninja Sage's draws: 1 / 3 / 6 for tokens, 1 / 3 with free spins (its gacha coins)
        'price' => [1 => [60, 54], 3 => [120, 108], 6 => [300, 270]],   // draws => [free account, Ninja Emblem] tokens: Ninja Sage's 1:2:5 (its 50/100/250) on our x1 price
        'free_daily' => [1, 2],                          // free spins a day [free account, Ninja Emblem]
        'tiers' => ['grand' => 15, 'rare' => 135, 'common' => 850],   // per 1000 spins
        'grand' => ['costumes' => 1, 'skills' => 1, 'pets' => 1],
        'rare' => ['weapons' => 2, 'back_items' => 2, 'accessories' => 2],
        'common' => [
            ['gold20000', 260], ['gold50000', 110], ['item500_5', 180], ['item509_3', 150],
            ['token10', 120], ['item500_10', 60], ['token30', 20],
        ],
        // spins this week => rewards ('rare' / 'grand' = one of this week's prizes of that tier);
        // one reward each and at most 8, like Ninja Sage's Bonus Reward window
        'bonus' => [10 => ['token30'], 20 => ['gold100000'], 30 => ['token50'], 45 => ['item500_20'],
            60 => ['rare'], 80 => ['token100'], 100 => ['grand']],
        'history' => 30,
    ],

    // Giveaway Center (Ninja Sage GiveawayCenter): free weekly raffles. Join once per account;
    // when the week ends the winners are drawn by themselves and get the prize by in-game mail.
    // Ninja Emblem users have 'emblem_tickets' tickets in each raffle.
    'giveaway' => [
        'event' => 'gj.giveaway',
        'emblem_tickets' => 2,
        // mystery_*: a "?" card; each winner gets a ported piece of that kind it can use and does not
        // have, picked for its level when the winners are drawn (Giveaway::resolve). Keep a slot's
        // place: a running week's entries are drawn by the slot they joined.
        'slots' => [
            ['prize' => 'mystery_costume', 'winners' => 3, 'level' => 5],
            ['prize' => 'mystery_skill', 'winners' => 3, 'level' => 10],
            ['prize' => ['token500'], 'title' => '500 Tokens', 'winners' => 5, 'level' => 5],
            ['prize' => 'mystery_weapon', 'winners' => 3, 'level' => 5],
            ['prize' => ['gold300000'], 'title' => '300,000 Gold', 'winners' => 5, 'level' => 1],
        ],
    ],

    // Mission Spin (Ninja Sage SpinMission): a spin for every per_spin missions won today, at most
    // max_daily [free account, Ninja Emblem]; wheel [reward, weight], "L*n" = level x n.
    'mission_spin' => [
        'per_spin' => 3,
        'max_daily' => [5, 8],
        // six prizes, as Ninja Sage's wheel (SpinMission: iconMc2_0..5)
        'wheel' => [
            ['goldL*150', 28], ['goldL*400', 12], ['xpL*150', 28],
            ['item500_3', 15], ['item509_2', 12], ['token10', 5],
        ],
    ],

    // Seasonal gachas (Ninja Sage ChristmasGacha, HalloweenGacha, ...): Daily Gacha with its own
    // calendar event and a theme (items named like it come first); no free spins. Its coins drop
    // in the battles of the season event 'coins_from' (Ninja Sage: "Drop item in Limited Event"),
    // 'coin_drop' = % chance of a coin for the easy / hard / boss battle; they stay all season.
    'seasonal' => [
        'gacha_halloween' => [
            'title' => 'Halloween Gacha', 'event' => 'gj.gacha_halloween', 'free_daily' => [0, 0],
            'coins_from' => 'ev_halloween', 'coin_drop' => [25, 50, 100],
            'theme' => '/halloween|pumpkin|witch|ghost|zombie|vampire|dracula|skeleton|spooky|haunt|werewolf|reaper|undead/i',
            'grand' => ['costumes' => 2, 'skills' => 1],
            'tagline' => 'Spooky prizes, this season only.',
            'info' => 'Halloween Gacha: themed costumes, gear and jutsu. Prizes you own never drop again.',
        ],
        'gacha_christmas' => [
            'title' => 'Christmas Gacha', 'event' => 'gj.gacha_christmas', 'free_daily' => [0, 0],
            'coins_from' => 'ev_christmas', 'coin_drop' => [25, 50, 100],
            'theme' => '/christmas|xmas|santa|snow|reindeer|winter|frozen|frost|gingerbread/i',
            'grand' => ['costumes' => 2, 'skills' => 1],
            'tagline' => 'Winter prizes, this season only.',
            'info' => 'Christmas Gacha: themed costumes, gear and jutsu. Prizes you own never drop again.',
        ],
        'gacha_summer' => [
            'title' => 'Summer Gacha', 'event' => 'gj.gacha_summer', 'free_daily' => [0, 0],
            'coins_from' => 'ev_summer', 'coin_drop' => [25, 50, 100],
            'theme' => '/summer|beach|surf|swim|lifeguard|shark|tropical|coconut/i',
            'grand' => ['costumes' => 2, 'skills' => 1],
            'tagline' => 'Beach prizes, this summer only.',
            'info' => 'Summer Gacha: themed costumes, gear and jutsu. Prizes you own never drop again.',
        ],
        'gacha_valentine' => [
            'title' => 'Valentine Gacha', 'event' => 'gj.gacha_valentine', 'free_daily' => [0, 0],
            'coins_from' => 'ev_valentine', 'coin_drop' => [25, 50, 100],
            'theme' => '/valentine|love|heart|cupid|rose/i',
            'grand' => ['costumes' => 2, 'skills' => 1],
            'tagline' => 'Lovely prizes, this season only.',
            'info' => 'Valentine Gacha: themed costumes, gear and jutsu. Prizes you own never drop again.',
        ],
        'gacha_easter' => [
            'title' => 'Easter Gacha', 'event' => 'gj.gacha_easter', 'free_daily' => [0, 0],
            'coins_from' => 'ev_easter', 'coin_drop' => [25, 50, 100],
            'theme' => '/easter|bunny|rabbit|egg/i',
            'grand' => ['costumes' => 2, 'skills' => 1],
            'tagline' => 'Easter prizes, this season only.',
            'info' => 'Easter Gacha: themed costumes, gear and jutsu. Prizes you own never drop again.',
        ],
        'gacha_anniversary' => [
            'title' => 'Anniversary Gacha', 'event' => 'gj.gacha_anniversary', 'free_daily' => [0, 0],
            'coins_from' => 'ev_anniversary', 'coin_drop' => [25, 50, 100],
            'theme' => '/anniversary|lucky|fortune|god|wealth|festival/i',
            'grand' => ['costumes' => 2, 'skills' => 1],
            'tagline' => 'Anniversary prizes, this season only.',
            'info' => 'Anniversary Gacha: themed costumes, gear and jutsu. Prizes you own never drop again.',
        ],
    ],

    // Exotic Packages (Ninja Sage ExoticPackage): theme sets (costume, hair, weapon, back item...)
    // picked every week; price = pieces (kind + level x per_level) minus 'discount' %, x90.
    'exotic' => [
        'event' => 'gj.exotic',
        'per_week' => 3,
        'prices' => ['set' => 590, 'hair' => 290, 'wpn' => 390, 'back' => 350, 'acsy' => 290],
        'per_level' => 3,
        'discount' => 30,
        'emblem_discount' => 20,
    ],

    // Jutsu Market (Ninja Sage LimitedStore): 'offers' jutsu a day for each ninja (usable at its
    // level, not known yet); price base + level x per_level (x90, Emblem 20% off); refreshes:
    // 'free_refreshes' a day, then 'refresh' tokens [free account, Ninja Emblem].
    'market' => [
        'event' => 'gj.market',
        'offers' => 3,
        'base' => 590,
        'per_level' => 6,
        'free_refreshes' => 1,
        'refresh' => [50, 40],
        // 3.3's own package kinjutsu the market also sells (players asked for them), at package-like
        // prices (Soul Impulse sells for 2,199): skill => tokens; Ninja Emblem 20% less
        'extra' => [
            'skill690' => 1499, 'skill691' => 2499,                       // Kinjutsu: Throwing Shield / Throwing Shield Plus
            'skill813' => 1999, 'skill814' => 2499, 'skill815' => 2999,   // Kinjutsu: Susanoo no Mikoto / Complete / Perfect
            'skill672' => 1499,                                           // Kinjutsu: Lightning Style Bunshin
        ],
    ],

    // Chunin Packages (Ninja Sage ChuninPackages, on its HUD for a Genin at the level cap): the
    // Chunin Package for tokens, once per ninja; the Chakra Ancestor Package is sold in the Store
    // (store_packages 'ns.ancestor').
    'chunin' => [
        'items' => ['skill399', 'wpn864', 'back536'],
        'price' => 2000,
    ],

    // Ninja Sage's package sale (its ElementalArsPackage screen, opened by the HUD's package button
    // while a sale runs): the packages of gamedata ns/packages.json '<set>' (tools/ninjasage/
    // port_packages.py), sold in the Store while the calendar event runs. 'prices' in cents, one per
    // package (Ninja Sage: IDR 100,000 / 250,000 / 500,000 / 1,000,000).
    'ns_packages' => [
        'event' => 'gj.ns_packages',
        'set' => 'shangri-la',
        'title' => 'Shangri-La Packages',
        'prices' => [625, 1500, 3000, 6000],
    ],

    // Store packages the game shows on Ninja Sage's own screens, beside the sale above
    // (App\Support\StorePackages: rows of token_packages found by code; `php artisan events:seed`
    // adds the missing ones, then they are edited under Payments -> Store packages).
    'store_packages' => [
        // Chunin Packages' Chakra Ancestor Package (Ninja Sage: Rp 49,000)
        'ns.ancestor' => [
            'name' => 'Chakra Ancestor Package',
            'description' => 'Chakra Ancestor Hairstyle, Suit, Flame and Scepter. Recommended for the Chunin Exam!',
            'tokens' => 0, 'emblem' => false, 'rewards' => ['hair677', 'set2216', 'back605', 'wpn1341'],
            'price_cents' => 250, 'badge' => 'Chunin', 'sort' => 30,
        ],
        // Emblem+ of the Winter Pass (App\Game\Pass\SeasonPass): needs a Ninja Emblem for good
        'pass.plus.winter' => [
            'name' => 'Emblem+ (Winter Pass)',
            'description' => 'The Emblem+ rewards of every tier of the Winter Pass. For Ninja Emblem players.',
            'tokens' => 0, 'emblem' => false, 'rewards' => [],
            'price_cents' => 500, 'badge' => 'Pass', 'event' => 'pass.winter', 'sort' => 5,
        ],
        // Emblem+ of the Spring Pass (App\Game\Pass\SeasonPass): needs a Ninja Emblem for good
        'pass.plus.spring' => [
            'name' => 'Emblem+ (Spring Pass)',
            'description' => 'The Emblem+ rewards of every tier of the Spring Pass. For Ninja Emblem players.',
            'tokens' => 0, 'emblem' => false, 'rewards' => [],
            'price_cents' => 500, 'badge' => 'Pass', 'event' => 'pass.spring', 'sort' => 5,
        ],
        // Emblem+ of the Summer Pass (App\Game\Pass\SeasonPass): needs a Ninja Emblem for good
        'pass.plus.summer' => [
            'name' => 'Emblem+ (Summer Pass)',
            'description' => 'The Emblem+ rewards of every tier of the Summer Pass. For Ninja Emblem players.',
            'tokens' => 0, 'emblem' => false, 'rewards' => [],
            'price_cents' => 500, 'badge' => 'Pass', 'event' => 'pass.summer', 'sort' => 5,
        ],
        // Emblem+ of the Autumn Pass (App\Game\Pass\SeasonPass): needs a Ninja Emblem for good
        'pass.plus.autumn' => [
            'name' => 'Emblem+ (Autumn Pass)',
            'description' => 'The Emblem+ rewards of every tier of the Autumn Pass. For Ninja Emblem players.',
            'tokens' => 0, 'emblem' => false, 'rewards' => [],
            'price_cents' => 500, 'badge' => 'Pass', 'event' => 'pass.autumn', 'sort' => 5,
        ],
    ],

    // Season events (App\Game\Ui\Panels\SeasonEvent, Ninja Sage's event menus): fight the event's
    // ('bg': Hunting House background 0 dojo, 1 dark forest, 2 desert village, 3 lake, 4 ruins,
    // 5 Easter eggs, 6 shrine)
    // enemies for Event Points, prizes for points earned, an event shop. Enemies and prizes are
    // picked by themselves for every run from the Ninja Sage enemies / items matching 'enemies' /
    // 'items' (names). Prize words: costume (with its hair), hair, weapon, back, accessory, skill, pet.
    'event_defaults' => [
        'hearts' => [5, 8], 'refill_seconds' => 1800, 'refill_tokens' => 30,
        'points' => [10, 20, 35],                       // per win: one enemy, two enemies, the boss (Emblem +20%)
        'xp_per_level' => 150, 'gold_per_level' => 100,
        'milestones' => [
            100 => ['gold50000', 'item500_5'], 300 => ['weapon'], 600 => ['back', 'token30'],
            1000 => ['costume'], 1600 => ['skill'], 2500 => ['pet'],
        ],
        'shop' => [['accessory', 350], ['hair', 250], ['weapon', 450], ['item500_10', 80], ['gold100000', 120]],
        'jutsu' => 3, 'jutsu_price' => [1490, 1190],     // event jutsu for tokens [free account, Ninja Emblem]
        // events with Ninja Sage's own data (gamedata ns/events.json): wins of the other bosses
        // before the last one opens, and the Reward List prices in Event Points
        'final_unlock' => 25,
        'preview_price' => ['hair' => 250, 'set' => 600, 'back' => 450, 'weapon' => 450, 'skill' => 900],
        // the minigame of events whose Ninja Sage data has one (Christmas: Pet Frenzy; the
        // Anniversary's and the World Master Games' play it too): its own hearts, a 60 second round,
        // rewards by Ninja Sage's ranks (score up to E 20, D 40, C 60, B 80, A 120, S above):
        // [season gacha coins, Ninja Essence], a higher score is refused; an event without a season
        // gacha gets 'points_per_coin' Event Points for each coin
        'minigame' => [
            'hearts' => [5, 8], 'refill_seconds' => 1800, 'refill_tokens' => 20, 'seconds' => 60, 'max_score' => 70,
            'rewards' => ['E' => [1, 1], 'D' => [1, 2], 'C' => [2, 3], 'B' => [2, 4], 'A' => [3, 5], 'S' => [4, 6]],
            'points_per_coin' => 10,
        ],
    ],
    'events' => [
        'ev_newyear' => ['title' => 'Lucky Gods Festival', 'boss' => '/Bishamonten|Daikokuten/', 'bg' => 6, 'tagline' => 'The Seven Lucky Gods test the village.',
            'enemies' => '/Ebisu|Daikokuten|Fukurokuju|Jurojin|Hotei|Bishamonten|Benzaiten|Firecracker|Wood Dragon/',
            'items' => '/new year|lunar|dragon|lantern|firework|fortune|lucky|chinese|spring/i'],
        'ev_valentine' => ['title' => 'Chocolate Thieves', 'boss' => '/Queen of Hearts|Chocolate Thief Commander/', 'bg' => 0, 'tagline' => 'Thieves stole the Valentine chocolate!',
            'enemies' => '/Chocolate|Love Knight|Queen of Hearts|Spade Knight|Club Knight|Diamond Knight/',
            'items' => '/valentine|love|heart|cupid|rose|chocolate/i'],
        'ev_kaiju' => ['title' => 'Kaiju Rampage', 'boss' => '/Godzilla/', 'bg' => 2, 'tagline' => 'Giant monsters walk on the village.',
            'enemies' => '/Godzilla|Mothra|Rodan|Pangolin|Titan|Gorilla|Minotaur|Manticore|Basilisk|Leviathan/',
            'items' => '/dragon|beast|giant|titan|monster|mech/i'],
        'ev_yinyang' => ['title' => 'Yin & Yang', 'boss' => '/Taotie|Taowu/', 'bg' => 6, 'tagline' => 'Restore the balance of Yin and Yang.',
            'enemies' => '/Yang|Yin|Taowu|Taotie|Snake God|Pitch Black|Evil Star|Hellish Chainer|Demonic Treant|Chaotic Bull|Corrupted Dryad|Dark Garuda/',
            'items' => '/yin|yang|dark|light|shadow|holy|chaos/i'],
        'ev_underworld' => ['title' => 'Confronting Death', 'boss' => '/^Hades$/', 'bg' => 1, 'tagline' => 'The gates of the underworld are open.',
            'enemies' => '/Hades|Cerberus|Hell Worm|Hellish Spirit|Lost Soul|Boogeyman|Flying Head/',
            'items' => '/death|hell|reaper|soul|demon|grave|skull|dark/i'],
        'ev_kyunoki' => ['title' => 'Phantom Kyunoki', 'boss' => '/Kyunoki/', 'bg' => 1, 'tagline' => 'The phantom of Kyunoki rises again.',
            'enemies' => '/Kyunoki/',
            'items' => '/kyunoki|kyonoki|phantom|ghost|spirit/i'],
        'ev_summer' => ['title' => 'Summer Beach Invasion', 'boss' => '/Poseidon$|Ancient Sea Serpent/', 'bg' => 3, 'tagline' => 'Pirates and sea monsters on the beach!',
            'enemies' => '/Pigun|Shark|Jellyfish|Squid|Seahorse|Sea Serpent|Poseidon|Atlantean|Kappa/',
            'items' => '/summer|beach|surf|swim|lifeguard|shark|tropical|coconut|sea|ocean/i'],
        'ev_independence' => ['title' => 'Independence Festival', 'boss' => '/Boss Begal|Super Elite Begal/', 'bg' => 2, 'tagline' => 'Defend the festival from the Begal gang.',
            'enemies' => '/Begal|Sarong|Udin|Agus|Bambang|Nuruls|Leak|Garuda|Sembrani|Lembuswana|Besukih|Ahool|Orc/',
            'items' => '/independence|merdeka|patriot|freedom|garuda|batik|sarong/i'],
        'ev_halloween' => ['title' => 'Night of the Pumpkin King', 'boss' => '/Cursed Pumpkin King/', 'bg' => 1, 'tagline' => 'The Pumpkin King rises again.',
            'enemies' => '/^(?!Frozen).*(Pumpkin|Skeleton|Zombie|Headless|Cursed|Boogeyman|Lost Soul|Flying Head)/',
            'items' => '/halloween|pumpkin|witch|ghost|zombie|vampire|dracula|skeleton|spooky|haunt|werewolf|reaper|undead/i'],
        'ev_thanksgiving' => ['title' => 'Feast of Gratitude', 'boss' => '/Turkey Champ/', 'bg' => 0, 'tagline' => 'Save the harvest feast!',
            'enemies' => '/Cornfield|Cranberry|Farmer|Turkey/',
            'items' => '/harvest|autumn|farmer|turkey|corn|feast|thanks/i'],
        'ev_christmas' => ['title' => "Yuki Onna's Eternal Winter", 'boss' => '/Dark Santa|Xmas Ape King/', 'bg' => 4, 'tagline' => 'Yuki Onna brings an endless winter.',
            'enemies' => '/Frozen|Ice Bird|Xmas|Santa|Snow|Yuki/',
            'items' => '/christmas|xmas|santa|snow|reindeer|winter|frozen|frost|gingerbread/i'],
        // Ninja Sage's Easter 2025, Anniversary 2025 and World Master Games 2025 (ns/events.json)
        'ev_easter' => ['title' => 'Heavenly Beasts Easter', 'boss' => '/Kirin/', 'bg' => 2, 'tagline' => 'The heavenly beasts have come down for Easter.',
            'enemies' => '/Azure Dragon|Vermilion Bird|White Tiger|Black Turtle|Kirin/',
            'items' => '/easter|bunny|rabbit|egg|kirin|dragon|tiger|turtle|phoenix/i'],
        // 'extras': Ninja Sage's features of the event whose own buttons are in no file we have, as
        // planks in the borrowed menu's style (Panel.gjNsSeasonExtras): label, the menu plank whose
        // look (icon) it takes, and what it opens ("gjui:<key>" over the menu, "side:<3.3 panel>",
        // "minigame" = a round of Pet Frenzy with the event's minigame Hearts)
        'ev_anniversary' => ['title' => 'Anniversary Festival', 'boss' => '/Taikoman/', 'bg' => 6, 'tagline' => 'The Seven Lucky Gods celebrate our anniversary.',
            'enemies' => '/Ebisu|Daikokuten|Fukurokuju|Jurojin|Hotei|Bishamonten|Benzaiten|Taikoman/',
            'items' => '/anniversary|lucky|fortune|god|festival|wealth/i',
            'extras' => [
                ['label' => 'Set Package', 'art' => 'btn_package', 'open' => 'gjui:pkg_anniversary'],
                ['label' => 'Fukubukuro', 'art' => 'btn_materialmarket', 'open' => 'gjui:fukubukuro'],
                ['label' => 'Wishing Tree', 'art' => 'btn_rewardList', 'open' => 'side:Panel_Sixth_Anniversary_2015_wishing_tree'],
                ['label' => 'Minigame', 'art' => 'btn_battle', 'open' => 'minigame'],
            ]],
        'ev_wmg' => ['title' => 'World Master Games', 'boss' => '/Grand Master Titan/', 'bg' => 2, 'tagline' => 'The champions of the World Master Games want a match.',
            'enemies' => '/Titan|Leviathan|Gorilla/',
            'items' => '/tournament|badminton|football|racket|sport|champion|athlete/i',
            'extras' => [
                ['label' => 'Minigame', 'art' => 'btn_battle', 'open' => 'minigame'],
            ]],
        // Ninja Sage's Ramadhan Kareem 2025: a damage battle, alone, 7 turns; Event Points by the
        // damage (below 4,000 / at 4,000 / 8,000 / 12,000, Ninja Sage's tiers)
        'ev_ramadhan' => ['title' => 'Ramadhan Kareem', 'boss' => '/Ghost Spectre/', 'bg' => 1, 'tagline' => 'Strike the Ghost Spectre as hard as you can.',
            'enemies' => '/Ghost Spectre/', 'items' => '/ramadhan|ramadan|kareem|crescent|lantern|eid/i',
            'damage_points' => [10, 20, 35, 50]],
    ],

    // Icon of a calendar event's card in the Events window (any reward id); the rest show tokens.
    'hub_icons' => [
        'halloween2016' => 'pet194', 'kage9th' => 'wpn1602', 'gauntlet' => 'wpn1596', 'offer.merchant' => 'skill378',
        'offer.tailed_beasts' => 'pet141', 'offer.battle_soul' => 'skill368', 'offer.iron_patriot' => 'skill700',
        'offer.fathers_day' => 'skill418', 'fathersday2015' => 'pet145', 'offer.childrens_day' => 'pet210',
        'mothersday2016' => 'back585', 'wishing_tree' => 'wpn1214', 'offer.rabbit_boxing' => 'skill787',
        'soccer_fever' => 'wpn1587', 'monthly_package' => 'item503',
    ],
];
