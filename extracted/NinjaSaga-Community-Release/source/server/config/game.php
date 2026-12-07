<?php

/*
 * Classic Ninja Saga 3.3 game server settings.
 */
return [
    // Client build folder on the CDN (/cdn/swf/<build>/...).
    'client_build' => (string) env('GAME_CLIENT_BUILD', '3.3.00810'),

    // Gold a new character starts with.
    'start_gold' => (int) env('GAME_START_GOLD', 300),

    // Text of the in-game news ticker (SystemData.news).
    'news' => (string) env('GAME_NEWS', 'Welcome to Genjutsu!'),

    // PvP (Arena) and chat. The client opens http(s)://host:port/socket.io/1/ (Nginx -> pvp-server)
    // and a socket to host:port that Ruffle tunnels through /ws-proxy/pvp (socket-proxy).
    // host/port/secure are the public site address: left empty they come from APP_URL
    // (https://genjutsu.cc = genjutsu.cc, 443, secure), see PvpService::address().
    // Cooperative Hunting (PvE, Panel_PVE_2016): up to three ninjas against a multi-part boss
    // on the PvP socket server (pvp-server, server-side battle engine). App\Game\Pve\Pve.
    'pve' => [
        'enabled' => true,
        'min_level' => 20,
        // Energy: [free, emblem] maximum; +refill_amount every refill_seconds; full refill for tokens.
        'energy' => [50, 100],
        'refill_amount' => 10,
        'refill_seconds' => 3600,
        'refill_tokens' => 70,
        // A party whose levels differ by gap_bonus[0] or more gets gap_bonus[1] % more gold, xp,
        // score and drops (the panel promises this).
        'gap_bonus' => [40, 20],
        // Quest id = boss number x 10 + difficulty (the panel reads quest % 10 as the difficulty).
        // Difficulty: boss level, energy [create, join], score [create, join], xp, gold, material drops.
        'difficulty' => [
            0 => ['level' => 20, 'energy' => [10, 5], 'score' => [10, 8], 'xp' => 4000, 'gold' => 3000, 'drops' => [1, 2]],
            1 => ['level' => 40, 'energy' => [15, 8], 'score' => [20, 15], 'xp' => 10000, 'gold' => 6000, 'drops' => [2, 3]],
            2 => ['level' => 60, 'energy' => [20, 10], 'score' => [35, 25], 'xp' => 20000, 'gold' => 10000, 'drops' => [3, 4]],
            3 => ['level' => 80, 'energy' => [25, 12], 'score' => [50, 40], 'xp' => 35000, 'gold' => 15000, 'drops' => [4, 6], 'event_drops' => 'pve_extreme'],
        ],
        // The bosses (multi-part enemies; their AI is ported to pvp-server) and the materials they drop.
        'bosses' => [
            1 => ['enemy' => 'enemy501', 'materials' => ['item951', 'item952', 'item953']],     // Minotaur
            2 => ['enemy' => 'enemy533', 'materials' => ['item1028', 'item1029', 'item1030']],  // Cerberus
            3 => ['enemy' => 'enemy546', 'materials' => ['item1043', 'item1044', 'item1045']],  // Griffin
            4 => ['enemy' => 'enemy561', 'materials' => ['item1081', 'item1082', 'item1083']],  // Wanyudo
            5 => ['enemy' => 'enemy570', 'materials' => ['item1122', 'item1123', 'item1124']],  // Gashadokuro
        ],
        // Reward Upgrade (forge house): target, base (owned and given up), materials, gold.
        // "hair665|hair666" = boy|girl.
        'forge' => [
            // Minotaur
            ['target' => 'wpn1245', 'material' => ['item951' => 5, 'item952' => 5], 'gold' => 20000],
            ['target' => 'wpn1303', 'base' => 'wpn1245', 'material' => ['item951' => 10, 'item952' => 10, 'item953' => 3], 'gold' => 60000],
            ['target' => 'wpn1243', 'base' => 'wpn1303', 'material' => ['item951' => 20, 'item952' => 20, 'item953' => 8], 'gold' => 150000],
            ['target' => 'wpn1244', 'base' => 'wpn1243', 'material' => ['item951' => 30, 'item952' => 30, 'item953' => 15], 'gold' => 300000],
            ['target' => 'wpn1677', 'material' => ['item952' => 25, 'item953' => 20], 'gold' => 200000],
            ['target' => 'back594', 'material' => ['item951' => 15, 'item953' => 10], 'gold' => 100000],
            ['target' => 'back775', 'material' => ['item951' => 25, 'item952' => 25, 'item953' => 20], 'gold' => 250000],
            ['target' => 'back814', 'material' => ['item951' => 40, 'item952' => 40, 'item953' => 30], 'gold' => 500000],
            ['target' => 'pet191', 'material' => ['item951' => 30, 'item952' => 30, 'item953' => 30], 'gold' => 300000],
            ['target' => 'hair665|hair666', 'material' => ['item951' => 10, 'item952' => 10], 'gold' => 50000],
            // Cerberus
            ['target' => 'wpn1352', 'material' => ['item1028' => 5, 'item1029' => 5], 'gold' => 20000],
            ['target' => 'wpn1353', 'base' => 'wpn1352', 'material' => ['item1028' => 10, 'item1029' => 10, 'item1030' => 3], 'gold' => 60000],
            ['target' => 'wpn1354', 'base' => 'wpn1353', 'material' => ['item1028' => 20, 'item1029' => 20, 'item1030' => 8], 'gold' => 150000],
            ['target' => 'wpn1355', 'base' => 'wpn1354', 'material' => ['item1028' => 30, 'item1029' => 30, 'item1030' => 15], 'gold' => 300000],
            ['target' => 'wpn1356', 'material' => ['item1028' => 40, 'item1029' => 40, 'item1030' => 30], 'gold' => 500000],
            ['target' => 'back617', 'material' => ['item1028' => 15, 'item1030' => 10], 'gold' => 100000],
            ['target' => 'back829', 'material' => ['item1028' => 40, 'item1029' => 40, 'item1030' => 30], 'gold' => 500000],
            ['target' => 'acsy38', 'material' => ['item1029' => 20, 'item1030' => 15], 'gold' => 150000],
            ['target' => 'pet195', 'material' => ['item1028' => 30, 'item1029' => 30, 'item1030' => 30], 'gold' => 300000],
            ['target' => 'hair685|hair686', 'material' => ['item1028' => 10, 'item1029' => 10], 'gold' => 50000],
            // Griffin
            ['target' => 'wpn1412', 'material' => ['item1043' => 5, 'item1044' => 5], 'gold' => 20000],
            ['target' => 'wpn1413', 'base' => 'wpn1412', 'material' => ['item1043' => 10, 'item1044' => 10, 'item1045' => 3], 'gold' => 60000],
            ['target' => 'wpn1414', 'base' => 'wpn1413', 'material' => ['item1043' => 20, 'item1044' => 20, 'item1045' => 8], 'gold' => 150000],
            ['target' => 'wpn1415', 'base' => 'wpn1414', 'material' => ['item1043' => 30, 'item1044' => 30, 'item1045' => 15], 'gold' => 300000],
            ['target' => 'wpn1418', 'material' => ['item1043' => 40, 'item1044' => 40, 'item1045' => 30], 'gold' => 500000],
            ['target' => 'wpn1722', 'material' => ['item1044' => 50, 'item1045' => 40], 'gold' => 800000],
            ['target' => 'back642', 'material' => ['item1043' => 15, 'item1045' => 10], 'gold' => 100000],
            ['target' => 'pet200', 'material' => ['item1043' => 30, 'item1044' => 30, 'item1045' => 30], 'gold' => 300000],
            ['target' => 'hair719|hair720', 'material' => ['item1043' => 10, 'item1044' => 10], 'gold' => 50000],
            // Wanyudo
            ['target' => 'wpn1513', 'material' => ['item1081' => 5, 'item1082' => 5], 'gold' => 20000],
            ['target' => 'wpn1514', 'base' => 'wpn1513', 'material' => ['item1081' => 10, 'item1082' => 10, 'item1083' => 3], 'gold' => 60000],
            ['target' => 'wpn1511', 'base' => 'wpn1514', 'material' => ['item1081' => 20, 'item1082' => 20, 'item1083' => 8], 'gold' => 150000],
            ['target' => 'wpn1512', 'base' => 'wpn1511', 'material' => ['item1081' => 30, 'item1082' => 30, 'item1083' => 15], 'gold' => 300000],
            ['target' => 'wpn1530', 'material' => ['item1081' => 40, 'item1082' => 40, 'item1083' => 30], 'gold' => 500000],
            ['target' => 'back699', 'material' => ['item1081' => 25, 'item1083' => 20], 'gold' => 250000],
            ['target' => 'pet212', 'material' => ['item1081' => 30, 'item1082' => 30, 'item1083' => 30], 'gold' => 300000],
            ['target' => 'hair771|hair772', 'material' => ['item1081' => 10, 'item1082' => 10], 'gold' => 50000],
            // Gashadokuro
            ['target' => 'wpn1581', 'material' => ['item1122' => 30, 'item1123' => 30, 'item1124' => 20], 'gold' => 300000],
            ['target' => 'back734', 'material' => ['item1122' => 40, 'item1123' => 40, 'item1124' => 30], 'gold' => 500000],
            ['target' => 'back771', 'material' => ['item1122' => 20, 'item1124' => 15], 'gold' => 150000],
            ['target' => 'pet228', 'material' => ['item1122' => 30, 'item1123' => 30, 'item1124' => 30], 'gold' => 300000],
            ['target' => 'hair810|hair811', 'material' => ['item1122' => 10, 'item1123' => 10], 'gold' => 50000],
        ],
        // Monthly season: score ranking; at the end the top ranks get these by mail.
        'ranking_size' => 100,
        'season_rewards' => [
            ['ranks' => [1, 1], 'rewards' => ['token_500', 'gold_2000000']],
            ['ranks' => [2, 3], 'rewards' => ['token_300', 'gold_1000000']],
            ['ranks' => [4, 10], 'rewards' => ['token_150', 'gold_500000']],
            ['ranks' => [11, 50], 'rewards' => ['token_50', 'gold_200000']],
            ['ranks' => [51, 100], 'rewards' => ['gold_100000']],
        ],
    ],

    // In-game chat (pvp-server src/chat.js; App\Game\Chat\Chat): Global, Clan and Friends PM.
    'chat' => [
        'enabled' => (bool) env('GAME_CHAT_ENABLED', true),
        'min_level' => 3,                 // Global needs this level (Clan and PM do not)
        'max_length' => 150,
        'history' => 30,                  // messages shown when a channel opens
        'server_url' => (string) env('GAME_CHAT_SERVER_URL', 'http://127.0.0.1:3000'),   // pvp-server, for moderation
    ],

    'pvp' => [
        'enabled' => (bool) env('GAME_PVP_ENABLED', true),
        // empty = the site's own address from APP_URL (set these only for a different public address)
        'host' => (string) env('GAME_PVP_HOST', ''),
        'port' => (int) env('GAME_PVP_PORT', 0),
        'secure' => env('GAME_PVP_SECURE'),
        'name' => 'Genjutsu',
        'modes' => [true, true, true],             // 1v1, 2v2, 3v3
        'internal_secret' => (string) env('PVP_INTERNAL_SECRET', ''),
        // Season rating and PvP shop points per match (Zenshin rules: +10 / -5, never below 0).
        'rating' => ['win' => 10, 'lose' => 5],
        'shop_points' => ['win' => 5, 'lose' => 1, 'left' => 0],
        'min_rated_seconds' => 20,
        'max_rated_pairs_per_day' => 3,
        // Season ranking list (ArenaPanel2, 10 per page).
        'ranking_size' => 100,
        // Tournament: a ticket per match (10 tokens each, 1-10 per purchase), more points.
        'ticket_tokens' => 10,
        'tournament' => ['rating_multiplier' => 2, 'shop_multiplier' => 2],
        // Arena League (App\Game\Support\ArenaLeague): leagues by season rating; when a season ends
        // its standings freeze, rewards are mailed audit_hours later (players with min_matches rated
        // battles). Prize words (weapon, back, costume, skill, pet) are Ninja Sage items, new each season.
        'league' => [
            'min_matches' => 5,
            // Ninja Sage's eight leagues; their points are written on its league table too
            // (tools/client-build/ns-panels.mjs TEXTS.ArenaLeague)
            'leagues' => [
                ['name' => 'Bronze', 'min' => 0, 'rewards' => ['gold50000', 'item500_5']],
                ['name' => 'Silver', 'min' => 101, 'rewards' => ['gold100000', 'item500_10']],
                ['name' => 'Gold', 'min' => 251, 'rewards' => ['gold150000', 'token50']],
                ['name' => 'Platinum', 'min' => 501, 'rewards' => ['token100', 'weapon']],
                ['name' => 'Diamond', 'min' => 1001, 'rewards' => ['token200', 'back']],
                ['name' => 'Master', 'min' => 1501, 'rewards' => ['token300', 'costume']],
                ['name' => 'Grandmaster', 'min' => 2001, 'rewards' => ['token400', 'costume', 'weapon']],
                ['name' => 'Sage', 'min' => 3001, 'rewards' => ['token500', 'costume', 'back', 'weapon']],
            ],
            // [from rank, to rank, extra rewards]
            'top' => [[1, 1, ['token500', 'pet']], [2, 3, ['token300', 'skill']], [4, 10, ['token150']]],
        ],
    ],

    // Season check (App\Game\Seasons\Audit): after a clan, Arena or Cooperative Hunting season ends,
    // review_hours of fair check before the rewards are mailed; players can appeal their report
    // until appeal_days after it. Findings whose weights add up to disqualify_weight cost the rewards.
    'season_audit' => [
        'review_hours' => 24,
        'appeal_days' => 3,
        'disqualify_weight' => 3,
    ],

    // Monthly login stamps (Panel_New_Daily_Login). Six rewards at these stamped-day counts.
    // A "daily_stamp" event in the calendar can replace the table for a month.
    'daily_stamp' => [
        'days' => [3, 7, 12, 18, 24, 28],
        'rewards' => ['gold20000', 'item44_3', 'item48_3', 'gold80000', 'item52_3', 'token100'],
        'text' => 'Log in every day this month to collect stamps and rewards!',
    ],

    // Daily task (village side button): the reward is gold or xp, per character level.
    'daily_task' => [
        'gold_per_level' => 150,
        'xp_per_level' => 50,
    ],

    // Hunting House: five zones (the panel has slots 1-5). Each zone shows one entry of
    // its pool that the character's level allows, changing every rotation:
    // one boss = easy, two bosses = hard (drops from both). Event bosses (zone 0)
    // come from a "hunting_special" calendar event: params {"bosses": [["enemy200"], ...]}.
    'hunting' => [
        'rotation_hours' => 24,            // the panel says "New Bosses will appear at 00:00 everyday"
        'cost' => 5,                       // Kari Badges (item509) per fight
        'daily_badges' => [5, 10],         // free / emblem, once per game day (ConfirmationDoc shows x5 / x10)
        'drops_per_boss' => [3, 4],        // free / emblem
        'gold_per_level' => 40,            // HuntingHouse2.rewardGoldFactor
        'xp_per_level' => 50,              // HuntingHouse2.rewardXpFactor
        'dragon_ball_chance' => 15,        // % a win also drops a Dragon Ball (Dragon Hunt's "Get Dragon Ball")
        'zones' => [
            1 => [['enemy89'], ['enemy91'], ['enemy94'], ['enemy83'], ['enemy89', 'enemy91'], ['enemy91', 'enemy94']],
            2 => [['enemy88'], ['enemy83'], ['enemy88', 'enemy83'], ['enemy89', 'enemy94']],
            3 => [['enemy106'], ['enemy106', 'enemy88'], ['enemy259'], ['enemy260'], ['enemy261']],
            4 => [['enemy120'], ['enemy120', 'enemy106'], ['enemy262'], ['enemy263'], ['enemy265']],
            5 => [['enemy155'], ['enemy256', 'enemy257'], ['enemy256', 'enemy258'], ['enemy268', 'enemy269'], ['enemy268', 'enemy270'],
                ['enemy271'], ['enemy272'], ['enemy273'], ['enemy271', 'enemy272'], ['enemy272', 'enemy273']],
        ],
        // Event bosses of the panel's event slot (HuntingHouse2: these ids only), one a week while
        // the "hunting_special" event runs (every weekend) unless the event row names its own.
        'special_bosses' => ['enemy264', 'enemy200', 'enemy201', 'enemy202', 'enemy203', 'enemy210'],
        // the top zone that brings the bosses ported from Ninja Sage
        'ns_zone' => 5,
        // Bosses fought without badges (HuntingHouse2.attackBoss).
        'free_bosses' => ['enemy195', 'enemy196', 'enemy197', 'enemy198', 'enemy200', 'enemy201', 'enemy202', 'enemy203', 'enemy210'],
    ],

    // Daily Login (daily_login, GiftService.confirmDailyItemReward): the 5-day line, one claim
    // a day. [type, amount]: GOLD, TOKEN, TP, XP (levels), or an item id with its count.
    'daily_login' => [
        ['GOLD', 20000], ['item500', 2], ['item899', 1], ['item514', 1], ['TOKEN', 10],
    ],

    // Redeem Ticket (Ninja Sage RedeemTicket, App\Game\Ui\Panels\RedeemTicket): every per_tokens
    // tokens bought in the Store give a ticket (Ninja Sage, 2023: a ticket for 5,000 tokens, ten for
    // 50,000). What one ticket buys, in the order of the screen: Ninja Sage's own 500 tokens, 100
    // Friendship Kunai, 200 PvP points, 20 Moyai Coins and the Tailed Beast pet of the week; the rest
    // at 3.3's prices of 500 tokens (gold and TP / SS packages, 50-token stamina items, 10 prestige
    // or merit a token). A Dragon Ball package (a colour's seven balls, two each) costs 2 tickets.
    'redeem_ticket' => [
        'per_tokens' => 5000,
        'rewards' => [
            'tokens' => 500, 'gold' => 40000, 'tp' => 300, 'ss' => 300, 'prestige' => 5000, 'merit' => 5000,
            'friendship_kunai' => 100, 'pvp_coin' => 200, 'moyai' => 20, 'onigiri' => 10, 'vitality_gourd' => 10,
            'golden_stamina_roll' => 10, 'dragon_ball' => 1, 'pet' => 1,
        ],
        'dragon_ball_cost' => 2,
    ],

    // Daily Lucky Spin (dailyRouletteBtn, RouletteService.luckySpin): spins a day per account
    // (free / emblem), up to max_level. Logging in on consecutive days multiplies the prize
    // (multiplier[day - 1], day 15+ keeps the last); multipliers must be whole numbers.
    // Prizes are the wheel slots [slot, weight]; "itemrock" (a Gauntlet stone) only while the
    // Gauntlet event runs.
    'lucky_spin' => [
        'spins' => [1, 2],
        'max_level' => 100,
        'multiplier' => [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 6],
        'prizes' => [
            ['gold_500', 300], ['gold_2000', 250], ['gold_5000', 120], ['gold_10000', 50],
            ['token_1', 150], ['token_3', 60], ['token_5', 30], ['token_7', 12], ['token_100', 1],
            ['itemrock', 100],
        ],
        'rocks' => ['item1144', 'item1145', 'item1146', 'item1147', 'item1148', 'item1150'],
    ],

    // Eudemon Garden (hunting_house, EudemonGarden.*): fixed rooms of the old Hunting House.
    // Battles per room per day (free / emblem), more for tokens; a win gives the bosses' gold
    // and xp (+ per level), drops_per_boss of their materials and running event drops.
    // S-grade missions (Panel_80level_mission_map, SLevelMission.*): chapter 1, stages in order.
    // Energy 75 (one point back every refill_seconds), Advanced Ramen item900 = full,
    // Ramen item899 = +10, Advanced Ramen bought for ramen_tokens each.
    'slevel' => [
        'energy' => 75,
        'refill_seconds' => 600,
        'ramen_tokens' => 30,
        // stage => [mission, energy, gold, xp] as the map shows them
        'stages' => [
            ['msn274', 10, 5000, 82700], ['msn275', 12, 5300, 88600], ['msn276', 14, 5500, 92580],
            ['msn277', 16, 5600, 95430], ['msn278', 25, 5900, 100000],
        ],
        // One prize per win (weights), the reward list the result screen shows.
        'rewards' => [['item500_2', 35], ['item899', 20], ['item825', 20], ['item900', 8], ['item514', 10], ['item515', 5], ['item516', 2]],
    ],

    // Justice Badges of Hunting House and Eudemon Garden wins: [certain a game day, % chance after]
    'justice_badge' => [15, 20],

    // Divine Tree (App\Game\Ui\Panels\DivineTree, Ninja Sage game_data "divinetree"): plant one of the
    // trees, water it (free waterings a game day [free, Ninja Emblem]; more for 'water_tokens' each,
    // at most 'water_max' bought a day), harvest it at level 3. 'levels': tree XP from level 1 to 2
    // and 2 to 3 (Ninja Sage "experience" [0, 50, 100]); a watering gives 'xp' [min, max] (Ninja
    // Sage's "2~3 Days est."). Total harvests unlock 'buffs' (+% XP and gold from battles) and the
    // 'milestones' ("xp%2" = 2% of the level's XP, "petfood" = a random Pet Food, "a|b" = boy|girl).
    'divine_tree' => [
        'waterings' => [2, 3],
        'water_tokens' => 10,
        'water_max' => 20,
        'xp' => [25, 38],
        'levels' => [50, 100],
        'trees' => [
            ['tree_rubyapplewood', 'Ruby Applewood', 'A bright fruit tree with red apple-like fruits.', 'petfood'],
            ['tree_heartberryevergreen', 'Heartberry Evergreen', 'A conifer-like tree bearing big heart-shaped berries.', 'xp%2'],
            ['tree_moonshadebloom', 'Moonshade Blossom', 'A mystical purple tree with glowing berry clusters.', 'sp_20'],
            ['tree_rosethornsentinel', 'Rosethorn Sentinel', 'A dark, enchanted tree covered in blooming roses.', 'tp_20'],
            ['tree_nightpineberrycrest', 'Nightpine Berrycrest', 'A tall pine with dark forest berries.', 'gold_200000'],
            ['tree_twilightbloomspire', 'Twilight Bloomspire', 'A thin, tall stalk with a magical pink blossom on top.', 'token_20'],
        ],
        'buffs' => [10 => 2, 20 => 5],
        'milestones' => [
            [2, 'gold_100000'], [4, 'set24646|set24647'], [7, 'pet20036'], [10, 'acsy22118'],
            [14, 'back22320'], [18, 'wpn22327'], [23, 'pet20050'], [30, 'skill22254'],
        ],
        'pet_food' => ['item200', 'item201', 'item202', 'item203', 'item204'],
    ],

    'eudemon' => [
        'battles' => [1, 3],
        'extra_tokens' => 30,          // OldHuntingHouse.tokenFee
        'gold_per_level' => 40,
        'xp_per_level' => 40,
        'drops_per_boss' => [2, 3],
        // The Blacksmith House's magatama (3.3's materials item904-909), as the old Hunting House gave
        // them: one of the room's rank every win, sometimes a second; the rarest only in 5-star rooms.
        'magatama' => [
            'by_rank' => [1 => 'item904', 2 => 'item905', 3 => 'item906', 4 => 'item907', 5 => 'item908'],
            'extra_chance' => 20,
            'rare' => ['item909', 5],
        ],
        // [bosses, rank (1-5 stars)]
        'rooms' => [
            [['enemy89'], 1], [['enemy91'], 1], [['enemy94'], 1], [['enemy83'], 2], [['enemy88'], 2],
            [['enemy106'], 3], [['enemy259', 'enemy262'], 3], [['enemy260', 'enemy263'], 3],
            [['enemy120'], 4], [['enemy265', 'enemy266'], 4], [['enemy155'], 4],
            [['enemy256', 'enemy257'], 5], [['enemy268', 'enemy269'], 5], [['enemy271', 'enemy272'], 5], [['enemy273'], 5],
        ],
    ],

    // Automatic seasons, counted from the launch date (game timezone). Rewards are paid
    // to the mailbox when a season ends (scheduler). PvP has a break after each season.
    'seasons' => [
        // an empty value must not count from "today" (season 1 would restart every day)
        'start' => (string) (env('GAME_SEASON_START') ?: '2026-10-01'),
        'clan_days' => 28,
        'crew_days' => 28,
        'pve_days' => 28,          // two 14-day rounds
        'pvp_days' => 60,
        'pvp_break_days' => 7,
    ],

    // Daily Scratch (daily_login_4). Characters above level 20 can find a free card after
    // battles (chance per battle, up to free_per_day); token cards cost token_price
    // (discount_price while a "scratch_discount" event runs). Rewards: [type, amount, weight];
    // amounts "L*n" scale with the character level. Types: GOLD, XP% (of the level), TOKEN, TP, ITEM.
    // Clans (clan_panel / clan_shop). Prices the panel shows are fixed in the client;
    // reputation (clan) and prestige (member) per battle are this server's choice.
    'clan' => [
        'min_level' => 10,                 // ClanPanel.NEW_CLAN_LV_LIMIT
        'create_tokens' => 400,
        'start_slots' => 20,
        'max_slots' => 40,                 // the panel stops buying at 40
        'slot_tokens_per_slot' => 10,      // (slots + 10) * 10 clan tokens for +10 slots
        'rename_tokens' => 3000,           // clan tokens
        'start_stamina' => 100,
        'stamina_per_tick' => 30,          // + Ramen 10 per level, every 30 minutes
        'battle_stamina' => 10,
        'restore_stamina' => 50,           // 20 tokens or one Stamina Roll (item824)
        'restore_tokens' => 20,
        'stamina_item' => 824,
        'upgrade_stamina' => 50,           // +50 max stamina for 500 tokens, up to 200
        'upgrade_tokens' => 500,
        'max_stamina' => 200,
        'token_reserve' => 100,            // a member keeps 100 tokens when donating
        'tournament_unit_tokens' => 100,
        'max_recruits' => 2,
        'defenders' => 3,
        // Win: reputation 100 + 2 x the defenders' average level (+50% against a clan
        // with more reputation); the attacker gets the same as prestige. Loss: 20%.
        'rep_base' => 100,
        'rep_per_level' => 2,
        'rep_upset_bonus' => 50,
        'lose_prestige_percent' => 20,
        'daily_target' => 20000,           // clan reputation a day for the bonus
        'daily_bonus' => 2000,
        'history_days' => 7,
        'top_rewarded' => 30,              // clans rewarded at the end of a season
        // Season rewards by final rank (every member gets the rank's rewards by mail).
        'season_rewards' => [
            1 => ['token300', 'gold500000', 'item824_10'],
            2 => ['token200', 'gold300000', 'item824_8'],
            3 => ['token150', 'gold200000', 'item824_6'],
            10 => ['token50', 'gold100000', 'item824_3'],
            30 => ['token20', 'gold50000', 'item824_1'],
        ],
    ],

    // Market (App\Game\Ui\Panels\Market): 3.3's player market. Players sell Clan Tournament gear
    // (S36 to S60 weapons, clothing and back items, the clan season rewards) for Market Coins, which the
    // Bank turns into tokens and back. The Market building opens at level 10.
    'market' => [
        'enabled' => true,                 // kill switch: off closes listing, buying and the Bank
        'min_level' => 10,
        'max_listings' => 10,              // a character's items on sale at once
        'days' => 7,                       // unsold items come back by mail after this
        'price_min' => 10,                 // Market Coins
        'price_max' => 99999,
        'fee_percent' => 10,               // kept from every sale (rounded up) and gone; the seller gets the rest
        'bank_max' => 100000,              // per conversion; 1 token = 1 Market Coin both ways
        'block_shared_device' => true,     // no trades between accounts that played on one device (30 days)
        'tradable' => '/^S(3[6-9]|[45]\d|60)\s/',   // item names
    ],

    // Crew (App\Game\Crew, docs/ninja-sage-port/CREW.md): Ninja Sage's crew war on 3.3's Crew building.
    // Seasons: game.seasons.crew_days, split into preparation, Phase 1 (boss battles), Phase 2 (castle
    // war) and the results (the rest). Money values from Ninja Sage's screens.
    'crew' => [
        'enabled' => true,                 // kill switch
        'min_level' => 40,
        'create_tokens' => 1000,
        'rename_tokens' => 3000,           // crew tokens
        'rename_days' => 30,               // between renames; closed the last 7 days of a season
        'members' => ['start' => 20, 'top' => 40, 'step' => 10, 'token_each' => 10],   // upgrade: new max x token_each crew tokens
        'rejoin_hours' => 24,              // after leaving or being kicked
        'requests' => 10,                  // join requests a ninja may have open
        'phases' => [11, 4, 12],           // days: preparation, Phase 1, Phase 2 (results: the rest)
        'stamina' => ['max' => 100, 'top' => 200, 'regen' => 30, 'cost' => 10, 'refill' => 50, 'refill_tokens' => 10,
            'upgrade' => 50, 'upgrade_tokens' => 500],
        'roll' => 'item941',               // Golden Stamina Roll: refills stamina
        'gourd' => 'item939',              // Vitality Gourd: recovers a castle wall
        // Phase 2 in Ninja Sage's "life bar" units (its Bath House adds 3000 to 9000, a gourd mends 50,
        // 50 tokens mend 100): an attack hits for level x per_level + base (+-20%, ~180 at Lv 80),
        // the wall first, then a defender; merit per damage point of these attacks
        'wall' => 10000,                   // a castle wall's life, + Bath House
        'attack' => ['base' => 20, 'per_level' => 2, 'merit' => 2],
        'defender_life_per_level' => 10,   // a defender's life in Phase 2 (Lv 80: 800)
        'recover' => ['free' => 20, 'minutes' => 30, 'gourd' => 50, 'tokens' => 50, 'token_life' => 100],   // free: + Kushi Dango
        'role_hours' => 6,                 // between role switches (attacker, defender)
        'phase1_turns' => 10,              // a Phase 1 boss battle: the damage of these turns counts
        'kill_merit' => 500,               // a boss killed within the turns
        'minigame' => ['plays' => 3, 'time_tokens' => 5, 'heart_tokens' => 10],   // plays a day (+ Tea House); +10 s, +1 heart
        'pool' => ['base' => 10000, 'share' => 50, 'cap' => 1000000],   // tokens: base + share % of crew war spending
        'merit_per_damage' => 0.2,
        'donate_max' => ['gold' => 100000000, 'tokens' => 100000],      // per donation
    ],

    // Battle revive (Battle: "revive by using 50 token? (Revert 30% HP)").
    'revive_tokens' => 50,

    // 9th Friendship Box (item1143): one weighted reward per box, as [reward id, weight].
    'friendship_box' => [
        ['gold10000', 35], ['gold25000', 15], ['item44_3', 15], ['item48_3', 15], ['item52_2', 10], ['item509_3', 7], ['token10', 3],
    ],

    'scratch' => [
        'min_level' => 21,
        'chance' => 15,
        'free_per_day' => 3,
        'low_free_per_day' => [3, 6],      // level 20 and below (daily_login_3): free / emblem
        'token_price' => 5,
        'discount_price' => 3,
        // XP% = percent of the xp between the level and the next. Since 2026-11-23 2/4 and 2/3 (they
        // were 5/10 and 15/25: a level cost about 70 tokens of cards).
        'free' => [
            ['GOLD', 'L*100', 30], ['GOLD', 'L*200', 15], ['XP%', 2, 20], ['XP%', 4, 10],
            ['ITEM', 509, 12], ['TP', 2, 8], ['TOKEN', 2, 5],
        ],
        'token' => [
            ['GOLD', 'L*300', 22], ['XP%', 2, 18], ['XP%', 3, 10], ['ITEM', 509, 15],
            ['TP', 5, 12], ['TOKEN', 5, 12], ['TOKEN', 10, 6], ['TOKEN', 50, 1],
        ],
    ],

    // Invite Friends panel: rewards for Friendship Kunai (one per invited friend who reaches
    // the invite level, App\Support\Referrals). [rewardId, amount, kunai]; the first is the featured one.
    'invite_shop' => [
        ['back_811', 1, 10],        // S116 Eternal Bond
        ['skill_438', 1, 5],        // Friends Prayer Jutsu
        ['material_635', 5, 1],     // 5 Crystals of Kari
        ['token_100', 100, 1],
        ['gold_200000', 200000, 1],
    ],

    // Friends per character (free / Ninja Emblem), in game and on the website.
    'friends' => ['limit' => [100, 200]],

    // Monthly packages (popup_4th_claim_code*). As the popup says: every store purchase of a Ninja
    // Emblem or a package of at least min_tokens gives one claim. The buyer chooses the package at
    // the Store checkout and gets it by in-game mail or claims it with the map's "Package" button,
    // which opens the chosen package's own popup (each package once per character, ever; a claim
    // without a choice is for the month's package). months: the featured package per month; choices:
    // what is offered beside it, 'all' or N (the featured one and the next N-1 of the months).
    // game_events rows "monthly_package" override both: params.package (featured), params.packages.
    'monthly_package' => [
        'min_tokens' => 18800,
        'choices' => 'all',
        'months' => [
            1 => 'sakura', 2 => 'valentine', 3 => 'march', 4 => 'april', 5 => 'may', 6 => 'june',
            7 => 'july', 8 => 'august', 9 => 'september', 10 => 'spooky', 11 => 'patriot', 12 => 'magic',
        ],
    ],
];
