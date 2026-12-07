<?php

/*
| Default event calendar of game server 1 (classic 3.3). `php artisan events:seed`
| writes missing rows into game_events; from then on the schedule (dates, on/off,
| button, news text) is edited in the admin panel. Gameplay settings (battles,
| rewards, forge recipes) stay here under 'play'.
|
| schedule: recurrence once|weekly|yearly|easter, rule as in game_events.
| params:   button/panel/tip/level  -> map side bar button (Events icon etc.)
|           news                    -> post published on the website when it starts
*/

return [

    // Seasonal looks (App\Support\Season, App\Support\SeasonMusic): while one runs the game wears it
    // (Christmas: snow falling and on the roofs; Halloween: its look) with its own music, and the
    // website too. They start with the season's first event (Christmas Gacha, Halloween Event).
    'theme.christmas' => [
        'name' => 'Christmas Village',
        'recurrence' => 'yearly',
        'rule' => ['from' => '12-01', 'to' => '01-06'],
        'params' => [
            'news' => [
                'title' => 'Christmas has come to the village',
                'summary' => 'Snow on the roofs, lights under the eaves and Christmas music until January 6.',
                'body' => "The village is dressed for Christmas:

"
                    . "- Snow falls and covers the roofs and the name plates.
"
                    . "- Red, green and gold lights hang under the eaves.
"
                    . "- The Christmas theme plays in the village and in battles. You can pick another track in the **Music** window.",
            ],
        ],
    ],
    'theme.halloween' => [
        'name' => 'Halloween Village',
        'recurrence' => 'yearly',
        'rule' => ['from' => '10-01', 'to' => '11-07'],
        'params' => [
            'news' => [
                'title' => 'Halloween has come to the village',
                'summary' => 'Halloween music plays in the village and in battles until November 7.',
                'body' => "Halloween is here! Its theme plays in the village and in battles. You can pick another track in the **Music** window.",
            ],
        ],
    ],

    // Seasonal Pass (App\Game\Pass\SeasonPass, config/pass.php): one pass a season, its run is the
    // occurrence of its event; it posts its own news when it starts.
    'pass.winter' => [
        'starts_at' => '2026-12-01 00:00:00',   // the first pass is the Winter Pass 2026
        'name' => 'Winter Pass',
        'recurrence' => 'yearly',
        'rule' => ['from' => '12-01', 'to' => '02-28'],
        'params' => [
            'news' => [
                'title' => 'The Winter Pass has begun!',
                'summary' => '50 tiers of rewards: snowy costumes, frost weapons and a winter pet.',
                'body' => "The **Winter Pass** is open: every won battle, Arena match and daily login fills it.

"
                    . "- **Free:** a reward every second tier for everyone.
"
                    . "- **Ninja Emblem:** a reward on every tier.
"
                    . "- **Emblem+:** the season's costumes, gear and a pet on the last tier.
"
                    . "- Three weekly challenges give extra Pass XP.

"
                    . "Open the **Pass** icon on the left side of the village.",
            ],
        ],
    ],
    'pass.spring' => [
        'starts_at' => '2026-12-01 00:00:00',   // the first pass is the Winter Pass 2026
        'name' => 'Spring Pass',
        'recurrence' => 'yearly',
        'rule' => ['from' => '03-01', 'to' => '05-31'],
        'params' => [
            'news' => [
                'title' => 'The Spring Pass has begun!',
                'summary' => '50 tiers of rewards: blossom costumes, spring weapons and a new pet.',
                'body' => "The **Spring Pass** is open: every won battle, Arena match and daily login fills it.

"
                    . "- **Free:** a reward every second tier for everyone.
"
                    . "- **Ninja Emblem:** a reward on every tier.
"
                    . "- **Emblem+:** the season's costumes, gear and a pet on the last tier.
"
                    . "- Three weekly challenges give extra Pass XP.

"
                    . "Open the **Pass** icon on the left side of the village.",
            ],
        ],
    ],
    'pass.summer' => [
        'starts_at' => '2026-12-01 00:00:00',   // the first pass is the Winter Pass 2026
        'name' => 'Summer Pass',
        'recurrence' => 'yearly',
        'rule' => ['from' => '06-01', 'to' => '08-31'],
        'params' => [
            'news' => [
                'title' => 'The Summer Pass has begun!',
                'summary' => '50 tiers of rewards: beach costumes, summer weapons and a new pet.',
                'body' => "The **Summer Pass** is open: every won battle, Arena match and daily login fills it.

"
                    . "- **Free:** a reward every second tier for everyone.
"
                    . "- **Ninja Emblem:** a reward on every tier.
"
                    . "- **Emblem+:** the season's costumes, gear and a pet on the last tier.
"
                    . "- Three weekly challenges give extra Pass XP.

"
                    . "Open the **Pass** icon on the left side of the village.",
            ],
        ],
    ],
    'pass.autumn' => [
        'starts_at' => '2026-12-01 00:00:00',   // the first pass is the Winter Pass 2026
        'name' => 'Autumn Pass',
        'recurrence' => 'yearly',
        'rule' => ['from' => '09-01', 'to' => '11-30'],
        'params' => [
            'news' => [
                'title' => 'The Autumn Pass has begun!',
                'summary' => '50 tiers of rewards: harvest costumes, autumn weapons and a new pet.',
                'body' => "The **Autumn Pass** is open: every won battle, Arena match and daily login fills it.

"
                    . "- **Free:** a reward every second tier for everyone.
"
                    . "- **Ninja Emblem:** a reward on every tier.
"
                    . "- **Emblem+:** the season's costumes, gear and a pet on the last tier.
"
                    . "- Three weekly challenges give extra Pass XP.

"
                    . "Open the **Pass** icon on the left side of the village.",
            ],
        ],
    ],

    'halloween2016' => [
        'name' => 'Halloween Event',
        'recurrence' => 'yearly',
        'rule' => ['from' => '10-01', 'to' => '11-07'],
        'params' => [
            'button' => 'event2017_icon', 'panel' => 'Halloween_2016', 'tip' => 'Halloween Event', 'level' => 5,
            'news' => [
                'title' => 'Halloween Event is here!',
                'summary' => 'Trick or treat, fight the Halloween monsters and forge spooky prizes in the Material House.',
                'body' => "The **Halloween Event** has started!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Halloween Event**.\n"
                    . "- **Battle** the Furious Zombie, Captain Skeleton, Golden Joker, Geisha Ghost and White Werewolf to collect **Silver Pumpkin Treats**.\n"
                    . "- **Trick or Treat**: ask your friends for **Gold Pumpkin Treats**.\n"
                    . "- Trade your treats in the **Material House** for the Pumpkin Raider pet, Halloween weapons, sets, hairstyles and back items.\n\n"
                    . "Ninja Emblem users get **8 Battle Hearts** instead of 5. Happy Halloween!",
            ],
        ],
    ],

    'double_xp' => [
        'name' => 'Weekend Double XP',
        'recurrence' => 'weekly',
        'rule' => ['days' => [6, 0]],
        'params' => [
            'news' => [
                'title' => 'Weekend Double XP is on!',
                'summary' => 'Every mission and battle gives double XP all weekend.',
                'body' => "It is the weekend: **every mission and battle gives double XP** until Sunday midnight (server time): missions, events, Hunting House, Eudemon Garden and more. Level up your ninja!",
            ],
        ],
    ],

    'hunting_drop' => [
        'name' => 'Hunting House Double Drops',
        'recurrence' => 'weekly',
        'rule' => ['days' => [5]],
        'params' => [
            'multiplier' => 2,
            'news' => [
                'title' => 'Double drops in the Hunting House!',
                'summary' => 'Bosses drop twice the materials today.',
                'body' => "Today every Hunting House boss drops **twice the materials**. Time to forge!",
            ],
        ],
    ],

    // Hunting House event boss every weekend (HuntingService: game.hunting.special_bosses, a
    // different one every week; free to fight).
    'hunting_special' => [
        'name' => 'Hunting House Special Boss',
        'recurrence' => 'weekly',
        'rule' => ['days' => [6, 0]],
        'params' => [
            'news' => [
                'title' => 'A special boss is in the Hunting House!',
                'summary' => 'This weekend a rare boss waits in the Hunting House, free to fight.',
                'body' => "A rare boss has come to the **Hunting House** for the weekend.

- Open the Hunting House and look for the event boss on the map.
- No Kari Badges needed. Its materials forge rare gear in the Material House.",
            ],
        ],
    ],

    'scratch_discount' => [
        'name' => 'Scratch Card Discount',
        'recurrence' => 'weekly',
        'rule' => ['days' => [3]],
        'params' => [],
    ],

    // Store sales (App\Support\StoreOffers): keys "store_sale.*", bonus_percent = extra tokens,
    // discount_percent = lower price, packages = package ids (empty = all). The best one running wins.
    'store_sale.payday' => [
        'name' => 'Payday Token Bonus',
        'recurrence' => 'monthly',
        'rule' => ['from' => 1, 'to' => 3],
        'params' => [
            'bonus_percent' => 15,
            'news' => [
                'title' => 'Payday Bonus: +15% tokens!',
                'summary' => 'For the first three days of the month every token package gives 15% more tokens.',
                'body' => "It is **Payday** on Genjutsu: every token package in the **Store** gives **15% bonus tokens** for the first three days of the month.\n\nRemember: every Ninja Emblem or 18,800+ token purchase also gives you this month's free **package** in the game.",
            ],
        ],
    ],

    'store_sale.halloween' => [
        'name' => 'Halloween Token Bonus',
        'recurrence' => 'yearly',
        'rule' => ['from' => '10-25', 'to' => '10-31'],
        'params' => [
            'bonus_percent' => 15,
            'news' => [
                'title' => 'Halloween Store Bonus: +15% tokens!',
                'summary' => 'The last week of October: 15% bonus tokens on every package.',
                'body' => "Spooky savings! Until Halloween night every token package in the **Store** gives **15% bonus tokens**.\n\nBuy a Ninja Emblem or an 18,800+ token package and claim the **Spooky Package** in the game, too.",
            ],
        ],
    ],

    'store_sale.blackfriday' => [
        'name' => 'Black Friday Sale',
        'recurrence' => 'yearly',
        'rule' => ['from' => '11-25', 'to' => '11-30'],
        'params' => [
            'discount_percent' => 15,
            'news' => [
                'title' => 'Black Friday: 15% off everything in the Store!',
                'summary' => 'Tokens and the Ninja Emblem are 15% cheaper until the end of November.',
                'body' => "The biggest sale of the year: **every package in the Store is 15% off** until the end of November, the Ninja Emblem included.",
            ],
        ],
    ],

    'store_sale.winter' => [
        'name' => 'Winter Festival Token Bonus',
        'recurrence' => 'yearly',
        'rule' => ['from' => '12-20', 'to' => '01-03'],
        'params' => [
            'bonus_percent' => 15,
            'news' => [
                'title' => 'Winter Festival: +15% tokens until January 3!',
                'summary' => 'Happy holidays! Every token package gives 15% bonus tokens.',
                'body' => "Happy holidays from Genjutsu! From December 20 to January 3 every token package in the **Store** gives **15% bonus tokens**.",
            ],
        ],
    ],

    'kage9th' => [
        'name' => 'Nine Kage (9th Anniversary)',
        'recurrence' => 'yearly',
        'rule' => ['from' => '08-01', 'to' => '08-31'],
        'params' => [
            'button' => 'kageskillBtn', 'panel' => 'kage_menu', 'tip' => 'Nine Kage', 'level' => 20,
            'news' => [
                'title' => 'The Five Kage have come to the village!',
                'summary' => 'Follow a Kage, train through 14 missions and earn their uniform, weapon and kinjutsu.',
                'body' => "To celebrate the anniversary, the **Five Kage** have come to the Fire Village.\n\n"
                    . "- Open the **Events** sign on the left side of the village, choose **Nine Kage** and pick the Kage you want to follow.\n"
                    . "- **Battle** the Tengu Goblin to collect **Kage Essences** (the essence of your Kage drops the most).\n"
                    . "- Complete the **14 missions** of your Kage to earn tokens, gold, Ninja Essences, the **Kage weapon**, the **Kage Uniform** and two **kinjutsu**.\n"
                    . "- Finished a Kage? Learn its **advanced kinjutsu** in the Kage Skill Package, then follow the next Kage.\n\n"
                    . "Battles use 10 energy; energy comes back by itself, or refill it for 100 tokens.",
            ],
        ],
    ],

    'gauntlet' => [
        'name' => 'Six-Element Gauntlet',
        'recurrence' => 'yearly',
        'rule' => ['from' => '05-01', 'to' => '05-31'],
        'params' => [
            'button' => 'GodSnapBtn', 'panel' => 'Popup_Gauntlet_menu', 'tip' => 'Six-Element Gauntlet', 'level' => 40,
            'news' => [
                'title' => 'The Six-Element Gauntlet has appeared!',
                'summary' => 'Collect the six stone fragments, implant them in the Gauntlet and unlock the God\'s Snap.',
                'body' => "A legendary weapon has been found: the **Six-Element Gauntlet**.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Six-Element Gauntlet** to get the Gauntlet and **Kinjutsu: Unstoppable Rage**.\n"
                    . "- Collect **stone fragments**: Wind Stones in the **Hunting House**, Earth and Chakra Stones in **S-grade missions**, Water Stones in the **Eudemon Garden**, Fire and Lightning Stones in **PvE Extreme mode**.\n"
                    . "- **Implant** the six stones to power up the Gauntlet and learn the six **Aspect** jutsu.\n"
                    . "- With every stone and Aspect, unlock the ultimate **Kinjutsu: God's Snap**.\n\n"
                    . "Stone fragments only drop while the event runs. Ninja Emblem users learn instantly and pay 20% less.",
            ],
        ],
    ],

    // Limited offers (config/packages.php): keys "offer.*". The packages of an offer can
    // only be bought while it runs; its button opens the offer panel.
    'offer.merchant' => [
        'name' => 'Mysterious Merchant',
        'recurrence' => 'weekly',
        'rule' => ['days' => [5, 6, 0]],
        'params' => [
            'button' => 'MysteriousMerchant_icon', 'panel' => 'limited_package_store_2018', 'popup' => true,
            'cls' => 'ninjasaga.linkage.LimitSkill2018', 'tip' => 'Mysterious Merchant', 'level' => 10,
            'news' => [
                'title' => 'The Mysterious Merchant is in the village!',
                'summary' => 'Legendary kinjutsu for a limited time, this weekend only.',
                'body' => "The **Mysterious Merchant** has arrived with a new **Legendary Skill Package**.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Mysterious Merchant**.\n"
                    . "- Every weekend he brings a different kinjutsu line; buy the first jutsu, then upgrade it step by step.\n"
                    . "- Ninja Emblem users pay **20% less**.\n\nHe leaves on Sunday at midnight (server time). Don't miss him!",
            ],
        ],
    ],

    // Special Deals (App\Game\Support\Deals): token deals in the client's own window. Automatic:
    // a new set every week from the items ported from Ninja Sage; the admin panel may override.
    'offer.deals' => [
        'name' => 'Special Deals',
        'recurrence' => 'weekly',
        'rule' => ['days' => [1, 2, 3, 4, 5, 6, 0]],
        'params' => [
            'button' => 'limitOfferBtn', 'tip' => 'Special Deals', 'level' => 5,
            // no 'deals': generated every week from the ported items (App\Game\Support\Deals::weekly)
            'news' => [
                'title' => 'Special Deals are open!',
                'summary' => 'New costumes, weapons and jutsu for tokens, limited per account.',
                'body' => "Open **Special Deals** on the left side of the village: brand-new costumes, hairstyles, weapons and jutsu.\n\n"
                    . "- A new set every week. Each deal can be bought once per account.\n- Ninja Emblem users pay **20% less**.",
            ],
        ],
    ],

    // Server-drawn windows (config/gjui.php) that run all year; switching the row off closes them.
    'gj.gacha' => [
        'name' => 'Daily Gacha',
        'recurrence' => 'weekly',
        'rule' => ['days' => [1, 2, 3, 4, 5, 6, 0]],
        'params' => [],
    ],
    'gj.giveaway' => [
        'name' => 'Giveaway Center',
        'recurrence' => 'weekly',
        'rule' => ['days' => [1, 2, 3, 4, 5, 6, 0]],
        'params' => [],
    ],
    'gj.exotic' => [
        'name' => 'Exotic Packages',
        'recurrence' => 'weekly',
        'rule' => ['days' => [1, 2, 3, 4, 5, 6, 0]],
        'params' => [],
    ],
    'gj.market' => [
        'name' => 'Jutsu Market',
        'recurrence' => 'weekly',
        'rule' => ['days' => [1, 2, 3, 4, 5, 6, 0]],
        'params' => [],
    ],
    'gj.monster_hunter' => [
        'name' => 'Monster Hunter',
        'recurrence' => 'weekly',
        'rule' => ['days' => [1, 2, 3, 4, 5, 6, 0]],
        'params' => [],
    ],
    // Ninja Sage's package sale (gjui.ns_packages): its packages are in the Store, its screen on the
    // map side bar, while this runs.
    'gj.ns_packages' => [
        'name' => 'Shangri-La Packages',
        'recurrence' => 'monthly',
        'rule' => ['from' => 10, 'to' => 16],
        'params' => [
            'news' => [
                'title' => 'Shangri-La Packages are here!',
                'summary' => 'Four limited packages with the Shangri-La costume, Vorpal jutsu, the Togetsu blade and Mimi, plus tokens and the Ninja Emblem.',
                'body' => "The **Shangri-La Packages** are on sale for one week: the Shangri-La costume and hairstyle, Marsh Daggers, the Vorpal kinjutsu, the Togetsu blade, the Vorpal Soul Collar and the pet Mimi, together with tokens and the permanent **Ninja Emblem**.\n\nOpen the **Package** button on the map side bar to preview them, then buy in the **Store**.",
            ],
        ],
    ],
    'gj.gacha_halloween' => [
        'name' => 'Halloween Gacha',
        'recurrence' => 'yearly',
        'rule' => ['from' => '10-01', 'to' => '11-07'],
        'params' => [
            'news' => [
                'title' => 'The Halloween Gacha is open!',
                'summary' => 'Spooky costumes, weapons and jutsu, only until early November.',
                'body' => "The **Halloween Gacha** is open: spin for themed costumes, weapons and jutsu.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose the Halloween Gacha.\n"
                    . "- Prizes you already own never drop again, and spin bonuses wait every week.",
            ],
        ],
    ],
    'gj.gacha_christmas' => [
        'name' => 'Christmas Gacha',
        'recurrence' => 'yearly',
        'rule' => ['from' => '12-01', 'to' => '01-06'],
        'params' => [
            'news' => [
                'title' => 'The Christmas Gacha is open!',
                'summary' => 'Snowy costumes, festive weapons and winter jutsu until January 6.',
                'body' => "The **Christmas Gacha** is open: spin for themed costumes, weapons and jutsu.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose the Christmas Gacha.\n"
                    . "- Prizes you already own never drop again, and spin bonuses wait every week.",
            ],
        ],
    ],
    'gj.gacha_summer' => [
        'name' => 'Summer Gacha',
        'recurrence' => 'yearly',
        'rule' => ['from' => '06-15', 'to' => '08-31'],
        'params' => [
            'news' => [
                'title' => 'The Summer Gacha is open!',
                'summary' => 'Swimsuits, surfboards and summer jutsu until the end of August.',
                'body' => "The **Summer Gacha** is open: spin for themed costumes, weapons and jutsu.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose the Summer Gacha.\n"
                    . "- Prizes you already own never drop again, and spin bonuses wait every week.",
            ],
        ],
    ],
    'gj.gacha_valentine' => [
        'name' => 'Valentine Gacha',
        'recurrence' => 'yearly',
        'rule' => ['from' => '02-01', 'to' => '02-21'],
        'params' => [
            'news' => [
                'title' => 'The Valentine Gacha is open!',
                'summary' => 'Valentine costumes, weapons and jutsu for three weeks only.',
                'body' => "The **Valentine Gacha** is open: spin for themed costumes, weapons and jutsu.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose the Valentine Gacha.\n"
                    . "- Prizes you already own never drop again, and spin bonuses wait every week.",
            ],
        ],
    ],
    'gj.gacha_easter' => [
        'name' => 'Easter Gacha',
        'recurrence' => 'easter',
        'rule' => ['before' => 10, 'after' => 10],
        'params' => [
            'news' => [
                'title' => 'The Easter Gacha is open!',
                'summary' => 'Bunny costumes, egg weapons and spring jutsu around Easter.',
                'body' => "The **Easter Gacha** is open: spin for themed costumes, weapons and jutsu.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose the Easter Gacha.\n"
                    . "- Prizes you already own never drop again, and spin bonuses wait every week.",
            ],
        ],
    ],

    'gj.gacha_anniversary' => [
        'name' => 'Anniversary Gacha',
        'recurrence' => 'yearly',
        'rule' => ['from' => '01-22', 'to' => '02-05'],
        'params' => [
            'news' => [
                'title' => 'The Anniversary Gacha is open!',
                'summary' => 'Lucky God costumes, gear and jutsu for our anniversary.',
                'body' => "The **Anniversary Gacha** is open: spin for themed costumes, weapons and jutsu.

"
                    . "- Open the **Events** sign on the left side of the village and choose the Anniversary Gacha.
"
                    . "- Rainbow Scrolls from the Anniversary Festival battles are free draws.",
            ],
        ],
    ],

    // Season events of the Events window (config/gjui.php events): the row decides when they run.
    'gj.ev_newyear' => [
        'name' => 'Lucky Gods Festival',
        'recurrence' => 'yearly',
        'rule' => ['from' => '01-01', 'to' => '01-21'],
        'params' => [
            'news' => [
                'title' => 'Lucky Gods Festival has begun!',
                'summary' => 'The Seven Lucky Gods have come to test the ninja of the village.',
                'body' => "The Seven Lucky Gods have come to test the ninja of the village.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Lucky Gods Festival**.\n"
                    . "- Win battles for **Event Points**: claim prizes as your points grow and spend them in the **Event Shop**.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_anniversary' => [
        'name' => 'Anniversary Festival',
        'recurrence' => 'yearly',
        'rule' => ['from' => '01-22', 'to' => '02-05'],
        'params' => [
            'news' => [
                'title' => 'The Anniversary Festival has begun!',
                'summary' => 'The Seven Lucky Gods and Taikoman celebrate our anniversary. Beat them all!',
                'body' => "The Seven Lucky Gods and Taikoman celebrate our anniversary. Beat them all!

"
                    . "- Open the **Events** sign on the left side of the village and choose **Anniversary Festival**.
"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.
"
                    . "- Wins drop Rainbow Scrolls for the **Anniversary Gacha**.
"
                    . "- Every token you spend in the game counts for **Token Spending**: 13 extra rewards up to a jutsu (Events sign, Main Events).
"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_valentine' => [
        'name' => 'Chocolate Thieves',
        'recurrence' => 'yearly',
        'rule' => ['from' => '02-07', 'to' => '02-21'],
        'params' => [
            'news' => [
                'title' => 'Chocolate Thieves has begun!',
                'summary' => 'The Chocolate Thieves and the Card Knights stole the village chocolate. Get it back!',
                'body' => "The Chocolate Thieves and the Card Knights stole the village chocolate. Get it back!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Chocolate Thieves**.\n"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_kaiju' => [
        'name' => 'Kaiju Rampage',
        'recurrence' => 'yearly',
        'rule' => ['from' => '03-10', 'to' => '03-31'],
        'params' => [
            'news' => [
                'title' => 'Kaiju Rampage has begun!',
                'summary' => 'Kaiju are rampaging near the village: Godzilla, Mothra, Rodan and more.',
                'body' => "Kaiju are rampaging near the village: Godzilla, Mothra, Rodan and more.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Kaiju Rampage**.\n"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_yinyang' => [
        'name' => 'Yin & Yang',
        'recurrence' => 'yearly',
        'rule' => ['from' => '04-10', 'to' => '04-30'],
        'params' => [
            'news' => [
                'title' => 'Yin & Yang has begun!',
                'summary' => 'The balance of Yin and Yang is broken and dark beasts roam the land.',
                'body' => "The balance of Yin and Yang is broken and dark beasts roam the land.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Yin & Yang**.\n"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_easter' => [
        'name' => 'Heavenly Beasts Easter',
        'recurrence' => 'easter',
        'rule' => ['before' => 10, 'after' => 10],
        'params' => [
            'news' => [
                'title' => 'Heavenly Beasts Easter has begun!',
                'summary' => 'The four heavenly beasts and Kirin have come down for Easter.',
                'body' => "The four heavenly beasts and Kirin have come down for Easter.

"
                    . "- Open the **Events** sign on the left side of the village and choose **Heavenly Beasts Easter**.
"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.
"
                    . "- Learn **Kirin Dash** and **Bewitching Eyes** in the event menu. Wins drop Beast Coins for the **Easter Gacha**.
"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_ramadhan' => [
        'name' => 'Ramadhan Kareem',
        'recurrence' => 'ramadan',
        'rule' => ['before' => 0, 'after' => 3],
        'params' => [
            'news' => [
                'title' => 'Ramadhan Kareem has begun!',
                'summary' => 'Face the Ghost Spectre alone: the harder you hit in 7 turns, the more Event Points.',
                'body' => "Face the Ghost Spectre alone: the harder you hit in 7 turns, the more Event Points.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Ramadhan Kareem**.\n"
                    . "- Your first win sends you a **free outfit and the Goat pet** by mail.\n"
                    . "- Every battle counts for the **battle milestones**. Learn **Dragon Kareem** in the event menu.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_wmg' => [
        'name' => 'World Master Games',
        'recurrence' => 'yearly',
        'rule' => ['from' => '05-10', 'to' => '05-31'],
        'params' => [
            'news' => [
                'title' => 'The World Master Games have begun!',
                'summary' => 'Grand Master Titan, Abbys Leviathan and Wrestling Gorilla want a match.',
                'body' => "Grand Master Titan, Abbys Leviathan and Wrestling Gorilla want a match.

"
                    . "- Open the **Events** sign on the left side of the village and choose **World Master Games**.
"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.
"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_underworld' => [
        'name' => 'Confronting Death',
        'recurrence' => 'yearly',
        'rule' => ['from' => '06-01', 'to' => '06-14'],
        'params' => [
            'news' => [
                'title' => 'Confronting Death has begun!',
                'summary' => 'Hades has opened the gates of the underworld. Send his army back!',
                'body' => "Hades has opened the gates of the underworld. Send his army back!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Confronting Death**.\n"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_summer' => [
        'name' => 'Summer Beach Invasion',
        'recurrence' => 'yearly',
        'rule' => ['from' => '07-01', 'to' => '07-31'],
        'params' => [
            'news' => [
                'title' => 'Summer Beach Invasion has begun!',
                'summary' => 'The Pigun pirates and the creatures of the deep are invading the summer beach.',
                'body' => "The Pigun pirates and the creatures of the deep are invading the summer beach.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Summer Beach Invasion**.\n"
                    . "- Win battles for **Event Points**: claim prizes as your points grow and spend them in the **Event Shop**.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_independence' => [
        'name' => 'Independence Festival',
        'recurrence' => 'yearly',
        'rule' => ['from' => '08-10', 'to' => '08-24'],
        'params' => [
            'news' => [
                'title' => 'Independence Festival has begun!',
                'summary' => 'The Begal gang wants to ruin the Independence Festival. Stop them!',
                'body' => "The Begal gang wants to ruin the Independence Festival. Stop them!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Independence Festival**.\n"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.\n"
                    . "- Every token you spend in the game counts for **Token Spending**: 13 extra rewards up to a jutsu (Events sign, Main Events).\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_kyunoki' => [
        'name' => 'Phantom Kyunoki',
        'recurrence' => 'yearly',
        'rule' => ['from' => '09-10', 'to' => '09-30'],
        'params' => [
            'news' => [
                'title' => 'Phantom Kyunoki has risen!',
                'summary' => 'The phantom of Kyunoki is back, with its head and both hands. Seal it again!',
                'body' => "The phantom of Kyunoki is back, with its head and both hands. Seal it again!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Phantom Kyunoki**.\n"
                    . "- Every win counts for the **battle milestones** (Power Gear of Kyonoki, Phantom Kyunoki Seals) and gives **Event Points** for the **Reward List**.\n"
                    . "- Learn **Kinjutsu: Kyunoki's Falling Omen** in the event menu.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_halloween' => [
        'name' => 'Night of the Pumpkin King',
        'recurrence' => 'yearly',
        'rule' => ['from' => '10-15', 'to' => '11-07'],
        'params' => [
            'news' => [
                'title' => 'Night of the Pumpkin King has begun!',
                'summary' => 'The Cursed Pumpkin King leads his undead army into the night.',
                'body' => "The Cursed Pumpkin King leads his undead army into the night.\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Night of the Pumpkin King**.\n"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_thanksgiving' => [
        'name' => 'Feast of Gratitude',
        'recurrence' => 'yearly',
        'rule' => ['from' => '11-20', 'to' => '12-01'],
        'params' => [
            'news' => [
                'title' => 'Feast of Gratitude has begun!',
                'summary' => 'Bandits want the village harvest. Protect the Feast of Gratitude!',
                'body' => "Bandits want the village harvest. Protect the Feast of Gratitude!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Feast of Gratitude**.\n"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],
    'gj.ev_christmas' => [
        'name' => "Yuki Onna's Eternal Winter",
        'recurrence' => 'yearly',
        'rule' => ['from' => '12-10', 'to' => '01-03'],
        'params' => [
            'news' => [
                'title' => "Yuki Onna's Eternal Winter has begun!",
                'summary' => 'Yuki Onna and her snow spirits want an endless winter. Save Christmas!',
                'body' => "Yuki Onna and her snow spirits want an endless winter. Save Christmas!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Yuki Onna's Eternal Winter**.\n"
                    . "- Every win counts for the **battle milestones** and gives **Event Points** for the **Reward List**.\n"
                    . "- Hearts come back by themselves. Ninja Emblem users get more Hearts and 20% more points.",
            ],
        ],
    ],

    // Material Markets (Christmas 2012 and Halloween 2012 in Ninja Saga): the seal scrolls that the
    // Hunting House bosses drop all year (District 3 Seal Scroll item643, Hunting Seal Scroll item641)
    // are traded for themed gear in the Material House while the season runs (play.forge below).
    'market.christmas' => [
        'name' => 'Christmas Material Market',
        'recurrence' => 'yearly',
        'rule' => ['from' => '12-10', 'to' => '01-03'],
        'params' => [
            'news' => [
                'title' => 'The Christmas Material Market is open!',
                'summary' => 'Trade your District 3 Seal Scrolls for Christmas weapons, back items and costumes.',
                'body' => "The **Christmas Material Market** is open until January 3.

"
                    . "- The Hunting House bosses drop **District 3 Seal Scrolls** all year.
"
                    . "- Trade them in the **Material House** for Christmas weapons, back items and costumes.",
            ],
        ],
    ],
    'market.halloween' => [
        'name' => 'Halloween Material Market',
        'recurrence' => 'yearly',
        'rule' => ['from' => '10-15', 'to' => '11-07'],
        'params' => [
            'news' => [
                'title' => 'The Halloween Material Market is open!',
                'summary' => 'Trade your Hunting Seal Scrolls for spooky weapons, back items and costumes.',
                'body' => "The **Halloween Material Market** is open until November 7.

"
                    . "- The Hunting House bosses drop **Hunting Seal Scrolls** all year.
"
                    . "- Trade them in the **Material House** for spooky weapons, back items and costumes.",
            ],
        ],
    ],

    'offer.tailed_beasts' => [
        'name' => 'Tailed Beast Week',
        'recurrence' => 'monthly',
        'rule' => ['from' => 15, 'to' => 21],
        'params' => [
            'button' => 'maskBtn', 'panel' => 'popup_tail_pet', 'popup' => true,
            'cls' => 'ninjasaga.linkage.paymentTailPet', 'tip' => 'Tailed Beasts', 'level' => 10,
            'news' => [
                'title' => 'Tailed Beast Week: the nine Bijuu pets are on sale!',
                'summary' => 'Ichibi to Kyubi, one week only.',
                'body' => "For one week the **nine Tailed Beasts** can be adopted as pets: **Ichibi, Nibi, Sanbi, Yobi, Gobi, Rokubi, Nanabi, Hachibi and Kyubi**.\n\n"
                    . "Open the **Events** sign on the left side of the village and choose **Tailed Beasts**, pick your beast and train it up. Don't miss it!",
            ],
        ],
    ],

    'offer.battle_soul' => [
        'name' => 'Limited Offer: Battle Soul',
        'recurrence' => 'monthly',
        'rule' => ['from' => 8, 'to' => 14],
        'params' => [
            'button' => 'limitOffer20200826Btn', 'panel' => 'Popup_IronManPackage_2019_Menu', 'tip' => 'Limited Offer: Battle Soul', 'level' => 1,
            'news' => [
                'title' => 'Limited Offer: Battle Soul',
                'summary' => 'The Iron Ninja clothing package and Kinjutsu: Phantom Impulse are back for one week.',
                'body' => "The **Battle Soul** limited offer is open for one week!\n\n"
                    . "- **Limited Package**: the new Iron Ninja clothing set with its hairstyle for only **299 tokens**.\n"
                    . "- **Skill Package**: learn **Kinjutsu: Phantom Impulse** and upgrade it to **Advance Phantom Impulse**.\n\n"
                    . "Open the **Events** sign on the left side of the village and choose **Limited Offer: Battle Soul**. Ninja Emblem users get 20% off the skills.",
            ],
        ],
    ],

    'offer.iron_patriot' => [
        'name' => 'Limited Offer: Iron Patriot',
        'recurrence' => 'monthly',
        'rule' => ['from' => 22, 'to' => 28],
        'params' => [
            'button' => 'Easter2020Btn', 'panel' => 'Popup_IronManPackage_2019_Menu2', 'tip' => 'Limited Offer: Iron Patriot', 'level' => 1,
            'news' => [
                'title' => 'Limited Offer: Iron Patriot',
                'summary' => 'Iron Patriot clothing for gold and Kinjutsu: Soul Impulse, one week only.',
                'body' => "The **Iron Patriot** limited offer is open for one week!\n\n"
                    . "- **Limited Package**: the Iron Patriot clothing set with its hairstyle for **1,000,000 gold**.\n"
                    . "- **Skill Package**: **Kinjutsu: Soul Impulse** and **Kinjutsu: Advance Soul Impulse**.\n\n"
                    . "Open the **Events** sign on the left side of the village and choose **Limited Offer: Iron Patriot**. Ninja Emblem users get 30% off the skills.",
            ],
        ],
    ],

    'offer.fathers_day' => [
        'name' => "Father's Day Package",
        'recurrence' => 'yearly',
        'rule' => ['from' => '06-10', 'to' => '06-24'],
        'params' => [
            'button' => 'dailyRewardClaimMaintenanceBtn', 'panel' => 'Popup_fatherday_2017_menu', 'tip' => "Father's Day Package", 'level' => 1,
            'news' => [
                'title' => "Father's Day Packages are here!",
                'summary' => 'A weapon, back item, clothing and the Patriarchal kinjutsu for a limited time.',
                'body' => "Celebrate **Father's Day** in the village!\n\n"
                    . "- **Ninja Package**: weapon, back item, hairstyle and a clothing set (the set is sold for gold).\n"
                    . "- **Skill Package**: **Kinjutsu: Patriarchal Faith** with a bonus clothing set, upgradable to **Patriarchal Devotion**.\n\n"
                    . "Open the **Events** sign on the left side of the village and choose **Father's Day Package**. Ninja Emblem users get 40% off the skills.",
            ],
        ],
    ],

    // Odin's Trial (Father's Day 2015, Popup_FatherDay_Event_2015_Menu, FathersDay2015.*): battles
    // against Odin, Huginn and Muninn for a Shrine Key each, the event shop and Little Sleipnir
    // for 25 Holy Light + 25 Holy Thunder. See play.fathersday2015.
    'fathersday2015' => [
        'name' => "Odin's Trial",
        'recurrence' => 'yearly',
        'rule' => ['from' => '06-12', 'to' => '06-30'],
        'params' => [
            'button' => 'TrialEmblemBtn', 'icon' => 'gj/icons/shrine_key.png', 'panel' => 'Popup_FatherDay_Event_2015_Menu',
            'tip' => "Odin's Trial", 'level' => 20,
            'news' => [
                'title' => "Odin's Trial has begun!",
                'summary' => 'Face Odin, Huginn and Muninn, collect Holy Thunder and tame Little Sleipnir, the eight-legged horse.',
                'body' => "The All-Father has come to the Village of Fire to find the best of the best: **Odin's Trial** is on!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Odin's Trial**.\n"
                    . "- Every ninja gets free **Shrine Keys** every day (more with the Ninja Emblem); more keys cost 10 tokens.\n"
                    . "- Use a key to battle **Odin, Huginn and Muninn** and win **Gungnir Fragments** and **Holy Thunder**.\n"
                    . "- Trade Gungnir Fragments in the **Material Market** for the **Sea King Halberd** and **Father's Treasure**.\n"
                    . "- Bring **25 Holy Light** and **25 Holy Thunder** to claim the ultimate reward: the pet **Little Sleipnir**.\n"
                    . "- The **Event Shop** sells Divine Wrath, Thunder Fall and Odin's Armor (free for Ninja Emblem users).",
            ],
        ],
    ],

    // Children's Day (childrenday_mainmenu_2018): the daily Sunflower Monster battle
    // (Panel_FathersDay2016_special_enemy, ChildrensDay2018.*), Sunflowers for the Material
    // House prizes, the Kinjutsu package and the Ninja Package (config/packages.php).
    'offer.childrens_day' => [
        'name' => "Children's Day",
        'recurrence' => 'yearly',
        'rule' => ['from' => '05-28', 'to' => '06-10'],
        'params' => [
            'button' => 'untiyBtn', 'icon' => 'gj/icons/sunflower.png', 'panel' => 'childrenday_mainmenu_2018',
            'tip' => "Children's Day", 'level' => 10,
            'news' => [
                'title' => "Happy Children's Day!",
                'summary' => 'The mutated Sunflower Monster is loose: beat it every day for huge XP and Sunflowers, and forge the Fierce Ghost weapons.',
                'body' => "A flower experiment went wrong and the **Sunflower Monster** escaped from the lab!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Children's Day**.\n"
                    . "- **Battle** the Sunflower Monster once a day (twice with the Ninja Emblem) for **2,500 XP per level** and a **Sunflower**.\n"
                    . "- Trade Sunflowers in the **Material House** for the pets **Light Shadow** and **Evil Shadow** and the **Fierce Ghost** weapons.\n"
                    . "- The **Skill Package** has the Kinjutsu **Game World Lightning Arrow Strike** (33% off for Ninja Emblem users).\n"
                    . "- The **Ninja Package** sells the Pixel Shuriken and the Sakura School uniform and hairstyle for gold.",
            ],
        ],
    ],

    // Mother's Day (Panel_MothersDay2016_special_enemy, MothersDay2016.*): the daily Blossom Spirit
    // battle, Carnations for the Material House prizes.
    'mothersday2016' => [
        'name' => "Mother's Day",
        'recurrence' => 'yearly',
        'rule' => ['from' => '05-05', 'to' => '05-18'],
        'params' => [
            'button' => 'sakura2020Btn', 'icon' => 'gj/icons/carnation.png', 'panel' => 'Panel_MothersDay2016_special_enemy',
            'tip' => "Mother's Day", 'level' => 10,
            'news' => [
                'title' => "Happy Mother's Day!",
                'summary' => 'Calm the Blossom Spirit every day for huge XP and Carnations, and forge Mother\'s Hug.',
                'body' => "The **Blossom Spirit** is blooming out of control in the Village of Fire!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Mother's Day**.\n"
                    . "- **Battle** the Blossom Spirit once a day (twice with the Ninja Emblem) for **2,500 XP per level** and **Carnations**.\n"
                    . "- Trade Carnations in the **Material House** for **Mother's Hug**, **Mother's Hug (II)**, the **Cherry Blossom** fan and the **Sakura Blossom Fan**.",
            ],
        ],
    ],

    // Wishing Tree (Panel_Sixth_Anniversary_2015_wishing_tree, WishingTree.*): a wish a day
    // (two with the Ninja Emblem) for xp, gold, TP, tokens or the secret Hornets Swords.
    'wishing_tree' => [
        'name' => 'Wishing Tree',
        'recurrence' => 'monthly',
        'rule' => ['from' => 15, 'to' => 21],
        'params' => [
            'button' => 'dailyRewardClaimToken201802Btn', 'icon' => 'gj/icons/wishing_tree.png', 'panel' => 'Panel_Sixth_Anniversary_2015_wishing_tree',
            'tip' => 'Wishing Tree', 'level' => 5,
            'news' => [
                'title' => 'The Wishing Tree is in bloom!',
                'summary' => 'Make a wish every day this week: xp, gold, TP, tokens and the secret Hornets Swords.',
                'body' => "The **Wishing Tree** has blossomed in the village!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Wishing Tree** and make a **wish every day** (twice with the Ninja Emblem).\n"
                    . "- Every wish shakes a prize off the tree: **XP**, **gold**, **TP**, **tokens** or a **Secret Scroll of Wisdom**.\n"
                    . "- The luckiest ninjas find the secret **Hornets Sword** and **Ultimate Hornets Sword**!",
            ],
        ],
    ],

    'offer.rabbit_boxing' => [
        'name' => 'Limited Skill Package: Rabbit Boxing',
        'recurrence' => 'easter',
        'rule' => ['before' => 7, 'after' => 7],
        'params' => [
            'button' => 'Easter2018Btn', 'panel' => 'Popup_skill787_2017_Package', 'popup' => true,
            'cls' => 'ninjasaga.linkage.Easter2017SkillPackage2', 'tip' => 'Limited Skill Package', 'level' => 1,
            'news' => [
                'title' => 'Easter kinjutsu: Esoteric Rabbit Boxing',
                'summary' => 'The Easter limited skill package is open for two weeks.',
                'body' => "Hop into Easter with the **Limited Skill Package**!\n\n"
                    . "- Learn **Kinjutsu: Esoteric Rabbit Boxing**.\n"
                    . "- Upgrade it to **Kinjutsu: Extreme Rabbit Boxing** for only a few tokens more.\n\n"
                    . "Open the **Events** sign on the left side of the village and choose **Limited Skill Package**. Ninja Emblem users get 20% off.",
            ],
        ],
    ],

    // Soccer Fever (SoccerFever_2018, Football2018.*): guess the champion and runner-up of a
    // simulated cup for tokens; teams drop out as the run goes on, the results come out
    // near the end (a news post) and the prizes are claimed in the panel. See play.soccer_fever.
    'soccer_fever' => [
        'name' => 'Soccer Fever',
        'recurrence' => 'yearly',
        'rule' => ['from' => '06-10', 'to' => '07-19'],
        'params' => [
            'button' => 'limitOfferBtn', 'icon' => 'gj/icons/soccer.png', 'panel' => 'SoccerFever_2018', 'tip' => 'Soccer Fever', 'level' => 1,
            'news' => [
                'title' => 'Soccer Fever: guess the champion!',
                'summary' => 'Pick the champion and runner-up of the Genjutsu Cup and win the Golden Football, Champion Jerseys and a Kinjutsu.',
                'body' => "The **Genjutsu Cup** has kicked off and **Soccer Fever** is here!\n\n"
                    . "- Open the **Events** sign on the left side of the village and choose **Soccer Fever**.\n"
                    . "- Pick the **Champion** and the **Runner-up** and place your guess. Every combination is one guess; place as many as you like.\n"
                    . "- Guesses cost **20 tokens** in the group stage, **150 tokens** in the quarter-finals and **800 tokens** in the semi-finals: guess early!\n"
                    . "- **First Prize** (champion and runner-up right): Kinjutsu: Flame Ball Shot, Golden Football, Champion Jerseys and 100,000 gold.\n"
                    . "- **Second Prize** (champion right): Golden Football and Champion Jerseys.\n"
                    . "- Everyone who guessed gets the **Golden Football**.\n\n"
                    . "The results are announced on the website shortly before the event ends; open the panel to claim your prize.",
            ],
        ],
    ],

    // Soccer Fever's Package menu (soccerfever_mainmenu_2018): the Pet Package and the Ninja
    // Package (App\Game\Ui\Panels\EventPackages, config packages.windows pkg_soccer), during the
    // Soccer Fever cup.
    'offer.soccer_packages' => [
        'name' => 'Soccer Fever Packages',
        'recurrence' => 'yearly',
        'rule' => ['from' => '06-10', 'to' => '07-19'],
        'params' => [
            'panel' => 'soccerfever_mainmenu_2018', 'tip' => 'Soccer Fever Packages', 'level' => 1,
            'news' => [
                'title' => 'Soccer Fever Packages are here!',
                'summary' => 'The Striker Wolf pet and the 2018 jerseys, for as long as Soccer Fever runs.',
                'body' => "Get ready for the **Genjutsu Cup** with the **Soccer Fever Packages**!\n\n"
                    . "- **Pet Package**: the **Striker Wolf** pet. Ninja Emblem users get 30% off.\n"
                    . "- **Ninja Package**: the **2018 NS Football Team Jersey** and the **2018 Argentina** jersey, for gold.\n\n"
                    . "Open the **Events** sign on the left side of the village and choose **Soccer Fever Packages**.",
            ],
        ],
    ],

    // ----------------------------------------------------------------------------
    'play' => [
        // District 3 Seal Scroll (643) / Hunting Seal Scroll (641) prizes; "Get it in" opens the Hunting House
        'market.christmas' => [
            'forge_panel' => 'hunting_house',
            'forge' => [
                // the Christmas Tree Sword line: each one is forged from the one before it (forge_base)
                'wpn952' => '643:15', 'wpn951' => '643:30', 'wpn950' => '643:45', 'wpn942' => '643:70',   // Christmas Tree Sword Lv20, New Lv40, Super Lv60, Real Lv80
                'wpn947' => '643:40', 'wpn1210' => '643:60', 'wpn946' => '643:80', 'wpn943' => '643:100',  // Christmas Blaze, Christmas Lance, Christmas Star Scepter, Christmas Scepter
                'back384' => '643:20', 'back386' => '643:20', 'back389' => '643:25', 'back393' => '643:25', 'back391' => '643:30',   // Jingle Bell, Christmas Wreath, Santa Gift Bag, Ninja Snowman, Christmas Deer
                'set1156' => '643:35', 'set1157' => '643:35', 'set1158' => '643:35', 'set1159' => '643:35',   // 2011 Christmas Elf Suit, 2011 Ninja Style Christmas Suit
                'set333' => '643:30', 'set334' => '643:30', 'set351' => '643:30', 'set352' => '643:30',       // Reindeer Costume, Snowman Costume
            ],
        ],
        'market.halloween' => [
            'forge_panel' => 'hunting_house',
            'forge' => [
                'wpn917' => '641:40', 'wpn1205' => '641:60',                                              // Vampire Claw, Malachite Grim Blade
                'back599' => '641:20', 'back271' => '641:30', 'back470' => '641:40', 'back251' => '641:60',   // Zombie Hand, Vampire Cloak, Skull Twins, Ghost Spider
                'set287' => '641:30', 'set288' => '641:30', 'set1126' => '641:35', 'set1127' => '641:35',     // Zombie, Vampire Suit
                'set1292' => '641:25', 'set1293' => '641:25', 'set1872' => '641:30', 'set1873' => '641:30',   // Brilliant Ghost Body Wrap, Halloween Spectral Uniform
            ],
        ],
        // Wishing Tree (App\Game\Services\WishingTreeService): wishes a day [free, emblem]; prizes
        // [reward, weight], "L*n" = level x n. During the Anniversary Festival the tree shakes Ninja
        // Sage's anniversary prizes (game_data anniv2025.wishing_tree: gold, tokens, TP, the White
        // Spiral Spear, Flying Oni Mask, Sacred Dragon Sword and Sealing Gourd).
        'wishing_tree' => [
            'wishes' => [1, 2],
            'prizes' => [
                ['gold_L*400', 300], ['xp_L*300', 250], ['tp_3', 120], ['tp_5', 60],
                ['token_5', 100], ['token_20', 25], ['item503', 15],
                ['wpn1214', 4], ['wpn1215', 1],
            ],
            'anniversary_prizes' => [
                ['gold_L*400', 350], ['tp_3', 150], ['tp_5', 70], ['token_5', 110], ['token_20', 30],
                ['wpn22321', 6], ['back22314', 6], ['back22315', 4], ['wpn22322', 2],
            ],
            // its Reward List then (the panel's seven slots: four other rewards, three secret ones)
            'anniversary_list' => ['gold0', 'tp0', 'token0', 'back22315', 'wpn22321', 'back22314', 'wpn22322'],
        ],

        // Monster Hunter (App\Game\Ui\Panels\MonsterHunter, Ninja Sage MonsterHunter): energy that
        // refills at 00:00 game time, a battle costs 'energy_cost'; the day's boss rotates through
        // 'bosses'; a win gives gold and XP of level * 2500 / 40 and 'drops' [[item, chance %]]
        // (Ninja Sage's reward slots). Its materials forge the Ninja Sage Monster Hunter gear in the
        // Material House ('forge'; costumes and hair for both genders).
        'gj.monster_hunter' => [
            'energy_max' => 100,
            'energy_cost' => 10,
            'bosses' => ['enemy20075', 'enemy20076', 'enemy20086'],   // Manticore, Basilisk, Minotaur
            'drops' => [['item22077', 15], ['item22076', 100], ['item22078', 40], ['item20874', 10]],   // Bone, Core, Eternal Core, Moyai Coin
            'forge_panel' => 'gjui:monster',
            'forge' => [
                // 22076 Mysterious Core, 22078 Eternal Core, 22077 Mysterious Bone
                'back22171' => '22076:30,22078:10',                                  // Tail of Monster
                'wpn22175' => '22076:50,22078:15,22077:8',                           // Mysterious Bone Sword
                'wpn22182' => '22076:50,22078:15,22077:8',                           // Staff of Mysterious Creature
                'set24436' => '22076:40,22078:12', 'set24437' => '22076:40,22078:12',   // Ancient Dragon Tribe Costume
                'set24438' => '22076:40,22078:12', 'set24439' => '22076:40,22078:12',   // Venomous Hunter Costume
                'set24786' => '22076:60,22078:20,22077:5', 'set24787' => '22076:60,22078:20,22077:5',   // Vampire Hunter Costume
                'hair24706' => '22076:30,22078:10,22077:3', 'hair24707' => '22076:30,22078:10,22077:3', // Vampire Hunter Hairstyle
                'set24788' => '22076:60,22078:20,22077:5', 'set24789' => '22076:60,22078:20,22077:5',   // Kitsune Costume
                'hair24708' => '22076:30,22078:10,22077:3', 'hair24709' => '22076:30,22078:10,22077:3', // Kitsune Mask
            ],
        ],

        // Daily special battles (App\Game\Services\DailyBossService): battles a day [free, emblem],
        // gold/xp per level as the panels show them, 'win_items' [[item, [min, max], chance %]].
        'offer.childrens_day' => [
            'slots' => [['enemy' => 'enemy532']],
            'daily' => [1, 2],
            'gold_per_level' => 100, 'xp_per_level' => 2500,
            'win_items' => [['item1009', [1, 1], 100]],      // Sunflower
            'forge_panel' => 'Panel_FathersDay2016_special_enemy',   // where Sunflowers come from
            'forge' => [
                'pet210' => '1009:10', 'pet211' => '1009:12',
                'wpn1460' => '1009:14', 'wpn1461' => '1009:10', 'wpn1462' => '1009:8', 'wpn1463' => '1009:5',
            ],
        ],
        'mothersday2016' => [
            'slots' => [['enemy' => 'enemy531']],
            'daily' => [1, 2],
            'gold_per_level' => 100, 'xp_per_level' => 2500,
            'win_items' => [['item1007', [1, 2], 100]],      // Carnation
            'forge' => [
                'back585' => '1007:8', 'back586' => '1007:16',
                'wpn1715' => '1007:10', 'wpn1116' => '1007:18',
            ],
        ],

        'fathersday2015' => [
            // One battle per Shrine Key (item877). A win: gold/xp as the panel shows them
            // ((400 + 40 x level) and (550 + 50 x level) for each of the three), Gungnir Fragments
            // and a chance of Holy Thunder.
            'slots' => [['enemy' => 'enemy400,enemy401,enemy402']],
            'gold_base' => 1200, 'gold_per_level' => 120,
            'xp_base' => 1650, 'xp_per_level' => 150,
            'drops' => 'App\Game\Events\FathersDay2015::battleDrops',
            'fragment' => ['item879', [2, 4]],          // Gungnir Fragment x2-4
            'thunder' => ['item880', [1, 2], 70],       // Holy Thunder x1-2, 70%
            'key' => 'item877', 'key_price' => 10, 'key_max' => 10,
            'free_keys' => [2, 4],                      // a day (free / emblem)
            'light' => 'item878', 'light_price' => 100, 'light_max' => 25,
            // Ultimate Reward: Little Sleipnir for 25 Holy Light + 25 Holy Thunder.
            'ultimate' => ['pet145', ['item878' => 25, 'item880' => 25]],
            // Event Shop, by the panel's package number: [reward (boy|girl), tokens, gold];
            // the third is free for Ninja Emblem users.
            'shop' => [
                1 => ['skill568', 1999, 0],
                2 => ['skill569', 0, 5000000],
                3 => ['set1938|set1939', 599, 0],
            ],
            'emblem_free' => 3,
            // Rewards List (Material Market), Gungnir Fragments item879.
            'forge' => [
                'wpn1162' => '879:60',
                'back431' => '879:30',
            ],
        ],

        'soccer_fever' => [
            // Stages: [part of the run, price in tokens, teams still in]. Guessing closes at
            // 'close', the results come out at 'result' (parts of the run, 0-1).
            'stages' => [[0, 20, 32], [0.5, 150, 8], [0.7, 800, 4]],
            'close' => 0.8,
            'result' => 0.85,
            // Team id (the panel's flag) => strength; the cup ranks them by weighted draw.
            'teams' => [
                1 => 5, 2 => 9, 3 => 10, 4 => 2, 5 => 3, 6 => 3, 7 => 10, 8 => 8, 9 => 5, 10 => 2, 11 => 4,
                12 => 8, 13 => 4, 14 => 6, 15 => 3, 16 => 9, 17 => 2, 18 => 4, 19 => 3, 20 => 8, 21 => 6,
                22 => 4, 23 => 2, 24 => 7, 25 => 4, 26 => 2, 27 => 2, 28 => 4, 29 => 2, 30 => 1, 31 => 5, 32 => 3,
            ],
            'names' => [
                1 => 'Switzerland', 2 => 'Argentina', 3 => 'France', 4 => 'Australia', 5 => 'Russia', 6 => 'Serbia',
                7 => 'Brazil', 8 => 'England', 9 => 'Colombia', 10 => 'Costa Rica', 11 => 'Poland', 12 => 'Germany',
                13 => 'Japan', 14 => 'Croatia', 15 => 'Korea', 16 => 'Spain', 17 => 'Iceland', 18 => 'Mexico',
                19 => 'Nigeria', 20 => 'Portugal', 21 => 'Uruguay', 22 => 'Sweden', 23 => 'Saudi Arabia', 24 => 'Belgium',
                25 => 'Senegal', 26 => 'Iran', 27 => 'Egypt', 28 => 'Morocco', 29 => 'Tunisia', 30 => 'Panama',
                31 => 'Denmark', 32 => 'Peru',
            ],
            // Prizes by tier (1 both right, 2 champion right, 3 took part), as the panel lists them;
            // "set1286|set1287" is the boy|girl set.
            'prizes' => [
                1 => ['skill868', 'wpn1587', 'set1286|set1287', 'gold_100000'],
                2 => ['wpn1587', 'set1286|set1287'],
                3 => ['wpn1587'],
            ],
        ],

        'halloween2016' => [
            // Halloween2016Battle: hearts (free / emblem), refill 1 per hour, refill to full for tokens.
            'hearts' => [5, 8],
            'refill_seconds' => 3600,
            'heart_set_tokens' => 30,   // the panel shows 30
            'xp_per_level' => 300,      // the panel shows 300 x level xp and gold
            'gold_per_level' => 300,
            // Five fixed enemy slots (the panel's challengeBattleObject) and what a win gives.
            'slots' => [
                ['enemy' => 'enemy534', 'reward' => 'item1027_1'],
                ['enemy' => 'enemy536', 'reward' => 'item1027_1'],
                ['enemy' => 'enemy537', 'reward' => 'item1027_2'],
                ['enemy' => 'enemy538', 'reward' => 'item1027_2'],
                ['enemy' => 'enemy535', 'reward' => 'item1027_3'],
            ],
            'bonus' => ['item1026_1', 10],          // 10% chance of a Gold Pumpkin Treat on top
            'milestones' => [50 => ['skill723']],   // the prize-list skill: mailed after 50 wins
            // Prize list (Material House): Gold Pumpkin item1026 + Silver Pumpkin item1027.
            'forge' => [
                'pet194' => '1026:25,1027:120',
                'wpn1337' => '1026:30,1027:150',
                'wpn1338' => '1026:20,1027:100',
                'wpn1339' => '1026:15,1027:80',
                'wpn1340' => '1026:10,1027:60',
                'back614' => '1026:12,1027:70',
                'set2212' => '1026:10,1027:50', 'set2213' => '1026:10,1027:50',
                'set2214' => '1026:10,1027:50', 'set2215' => '1026:10,1027:50',
                'hair673' => '1026:5,1027:30', 'hair674' => '1026:5,1027:30',
                'hair675' => '1026:5,1027:30', 'hair676' => '1026:5,1027:30',
            ],
        ],
        'gauntlet' => [
            // Popup_Gauntlet_menu (GodSnap.*). Prices [free, emblem] as the panel shows them.
            'weapon' => 'wpn1596', 'weapon_price' => [1299, 1039],
            'rage' => 'skill902', 'rage_price' => [2399, 1899],
            // Implant: slot => [stone, stones needed, gold]; Aspect jutsu: slot => [skill, stones, price].
            'gems' => [
                1 => ['item1144', 220, 100000], 2 => ['item1145', 220, 200000], 3 => ['item1146', 220, 300000],
                4 => ['item1147', 220, 400000], 5 => ['item1148', 220, 500000], 6 => ['item1150', 220, 700000],
            ],
            'aspects' => [
                1 => ['skill903', 150, [1799, 1399]], 2 => ['skill904', 150, [1999, 1599]], 3 => ['skill905', 150, [1599, 1279]],
                4 => ['skill906', 150, [1499, 1199]], 5 => ['skill907', 150, [1599, 1279]], 6 => ['skill926', 150, [1599, 1279]],
            ],
            // God's Snap: tokens, gold and this many of each stone; all gems and Aspects first.
            'snap' => 'skill908', 'snap_price' => [799, 639], 'snap_gold' => 6000000, 'snap_stones' => 70,
            'cooldown' => 86400,   // God's Snap and Unstoppable Rage: once a day in battle
            // Stone fragments while the event runs: source => [stones, [min, max] per win].
            'drops' => [
                'hunting' => [['item1145'], [3, 6]],
                'slevel' => [['item1148', 'item1150'], [3, 6]],
                'eudemon' => [['item1146'], [3, 6]],
                'pve_extreme' => [['item1144', 'item1147'], [3, 6]],
            ],
        ],
        'kage9th' => [
            // Special_enemy_one_9th: energy 50 (one point every 6 minutes), 10 per battle, full again for 100 tokens.
            'hearts' => [50, 50],
            'refill_seconds' => 360,
            'energy_cost' => 10,
            'refill_tokens' => 100,
            'no_energy' => 'You do not have enough energy. Wait for the refill or refill it with tokens.',
            'xp_per_level' => 300,      // the panel shows enemy571's 300 x level xp and 50 x level gold
            'gold_per_level' => 50,
            'slots' => [['enemy' => 'enemy571', 'reward' => 'item1126_1']],
            'drops' => 'App\Game\Events\KageEvent::battleDrops',
            // A win: essences of the followed Kage (free / emblem) and one essence of another element.
            'drop_own' => [3, 4],
            'drop_other' => 1,
            // The five Kage (ticket = selectKageMission number, the panel's kagePrefix order).
            'kages' => [
                'e1' => ['ticket' => 1, 'name' => 'Tsuchikage Ida', 'essence' => 'item1127', 'skills' => ['skill892', 'skill893'], 'advanced' => 'skill915', 'price' => [3299, 2309], 'weapon' => 'wpn1604', 'set' => ['set2576', 'set2577']],
                'l1' => ['ticket' => 2, 'name' => 'Raikage Gara', 'essence' => 'item1128', 'skills' => ['skill890', 'skill891'], 'advanced' => 'skill914', 'price' => [4099, 2869], 'weapon' => 'wpn1603', 'set' => ['set2574', 'set2575']],
                'f1' => ['ticket' => 3, 'name' => 'Hokage Yudai', 'essence' => 'item1126', 'skills' => ['skill888', 'skill889'], 'advanced' => 'skill913', 'price' => [4499, 3149], 'weapon' => 'wpn1602', 'set' => ['set2572', 'set2573']],
                'wa1' => ['ticket' => 4, 'name' => 'Mizukage Mamoru', 'essence' => 'item1129', 'skills' => ['skill896', 'skill897'], 'advanced' => 'skill916', 'price' => [4499, 3149], 'weapon' => 'wpn1606', 'set' => ['set2580', 'set2581']],
                'wi1' => ['ticket' => 5, 'name' => 'Kazekage Akina', 'essence' => 'item1130', 'skills' => ['skill894', 'skill899'], 'advanced' => 'skill917', 'price' => [4299, 3009], 'weapon' => 'wpn1605', 'set' => ['set2578', 'set2579']],
            ],
            // The 14 missions of every Kage: [essences needed, reward, missions that must be claimed first].
            // own = the Kage's essence, o1..o4 = the other four; skillA/skillB/weapon/set = the Kage's own prizes.
            'tree' => [
                [['own' => 10], 'gold100000', []],
                [['own' => 15], 'item500_3', [0]],
                [['own' => 15, 'o1' => 5], 'token50', [0]],
                [['own' => 25], 'skillA', [1, 2]],
                [['own' => 30, 'o2' => 10], 'gold200000', [3]],
                [['own' => 30, 'o3' => 10], 'item500_5', [3]],
                [['own' => 40], 'weapon', [4, 5]],
                [['own' => 45, 'o1' => 15], 'token100', [6]],
                [['own' => 45, 'o4' => 15], 'gold300000', [6]],
                [['own' => 60], 'set', [7, 8]],
                [['own' => 70, 'o2' => 20, 'o3' => 20], 'item503', [9]],
                [['own' => 70, 'o4' => 20, 'o1' => 20], 'token200', [9]],
                [['own' => 90, 'o2' => 25, 'o3' => 25], 'gold500000', [10, 11]],
                [['own' => 100, 'o1' => 30, 'o2' => 30, 'o3' => 30, 'o4' => 30], 'skillB', [12]],
            ],
            // By the number of Kage already learned (kageskillpanel): following another Kage costs
            // [tokens, each essence]; the advanced kinjutsu also needs this many of each essence.
            'switch' => [[250, 100], [500, 200], [1000, 400], [2000, 800]],
            'advanced_essences' => [0, 100, 200, 400, 800],
        ],
    ],
];
