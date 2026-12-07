<?php

/*
| In-game token/gold packages of game server 1 (classic 3.3), read by
| App\Game\Support\PackageShop. Contents and prices are the ones the client panels
| show, so they must not be changed here without changing the panel.
|
| Each package belongs to an offer: it can only be bought while the calendar event
| "offer.<offer>" runs (config/events.php, editable in the admin panel). The event
| puts the offer's button on the map side bar and posts the news.
|
| buy:  "Service.method" => [
|         offer   => offer key,
|         hash    => true when the client signs the option (getHash(option)),
|         options => [option => [
|             items       => rewards, or [male rewards, female rewards],
|             tokens      => price, or [free account, Ninja Emblem],
|             gold        => gold price,
|             requires    => items that must be owned first (upgrades),
|             replaces    => items taken away (an upgraded jutsu replaces the old one),
|             client_adds => the panel adds the items itself (no add_item_id in the reply),
|         ]],
|       ]
| The option is the call's first argument after the session key (0 when there is none).
*/

return [

    'buy' => [
        // "Limited Offer - Battle Soul" (Popup_IronManPackage_2019_Menu)
        'LimitedPackage201904.buyPackage' => ['offer' => 'battle_soul', 'options' => [
            1 => ['items' => [['set2654', 'hair834'], ['set2655', 'hair835']], 'tokens' => 299],
        ]],
        'LimitedPackage201904.buySkillPackage' => ['offer' => 'battle_soul', 'options' => [
            1 => ['items' => ['skill368'], 'tokens' => [1499, 1199], 'client_adds' => true],
        ]],
        'LimitedPackage201904.upgradeSkillPackacge' => ['offer' => 'battle_soul', 'options' => [
            0 => ['items' => ['skill369'], 'requires' => ['skill368'], 'replaces' => ['skill368'], 'tokens' => [1499, 1199], 'client_adds' => true],
        ]],

        // "Limited Offer - Iron Patriot" (Popup_IronManPackage_2019_Menu2)
        'IronMan2016.buyPackage' => ['offer' => 'iron_patriot', 'options' => [
            1 => ['items' => [['set2170', 'hair661'], ['set2171', 'hair662']], 'gold' => 1000000],
        ]],
        'LimitedPackage201904.buySkillPackage2' => ['offer' => 'iron_patriot', 'options' => [
            1 => ['items' => ['skill700'], 'tokens' => [2199, 1499]],
        ]],
        'LimitedPackage201904.upgradeSkillPackacge2' => ['offer' => 'iron_patriot', 'options' => [
            0 => ['items' => ['skill701'], 'replaces' => ['skill700'], 'tokens' => [2899, 1999]],
        ]],

        // "Children's Day" (childrenday_2018skill_package, popup_childrenday_package_2018)
        'ChildrensDay2018.buySkillPackage' => ['offer' => 'childrens_day', 'options' => [
            1 => ['items' => ['skill872'], 'tokens' => [299, 199]],
        ]],
        'ChildrensDay2018.buyPackage' => ['offer' => 'childrens_day', 'hash' => true, 'options' => [
            1 => ['items' => ['wpn1582'], 'gold' => 3000000],
            2 => ['items' => [['set2494'], ['set2495']], 'gold' => 3000000],
            3 => ['items' => [['hair786'], ['hair787']], 'gold' => 3000000],
        ]],

        // "Father's Day Package" (Popup_fatherday_2017_menu)
        'FathersDayPackage2017.buyPackage' => ['offer' => 'fathers_day', 'hash' => true, 'options' => [
            1 => ['items' => ['wpn1465'], 'tokens' => 999],
            2 => ['items' => ['back669'], 'tokens' => 999],
            3 => ['items' => [['set2364'], ['set2365']], 'gold' => 600000],
            4 => ['items' => [['hair733'], ['hair734']], 'tokens' => 399],
        ]],
        'FathersDay2016.buySkillPackage' => ['offer' => 'fathers_day', 'options' => [
            0 => ['items' => [['skill418', 'set1420'], ['skill418', 'set1421']], 'tokens' => [2499, 1499]],
        ]],
        'FathersDay2016.upgradeSkillPackacge' => ['offer' => 'fathers_day', 'options' => [
            0 => ['items' => ['skill500'], 'requires' => ['skill418'], 'replaces' => ['skill418'], 'tokens' => [1999, 1199]],
        ]],

        // "Limited Skill Package" - Esoteric Rabbit Boxing (Popup_skill787_2017_Package)
        'EasterEvent2017.buySkill2' => ['offer' => 'rabbit_boxing', 'options' => [
            0 => ['items' => ['skill787'], 'tokens' => [6999, 5599]],
        ]],
        'EasterEvent2017.upgradeSkill2' => ['offer' => 'rabbit_boxing', 'options' => [
            0 => ['items' => ['skill803'], 'requires' => ['skill787'], 'replaces' => ['skill787'], 'tokens' => [249, 199]],
        ]],
    ],

    // Packages of 3.3 event screens whose package popup no archive kept, sold in the client's GjUi
    // window over the screen (App\Game\Ui\Panels\EventPackages, config gjui.panels) while 'event'
    // runs. tabs: tab => [label, cards], a card as an option above (items, tokens [free, Ninja
    // Emblem] or gold, requires, replaces). A card's jutsu needs the ninja's level.
    'windows' => [
        // Mother's Day (the Package button of Panel_MothersDay2016_special_enemy): the Matriarchal
        // kinjutsu of 2016, a learn-and-upgrade line for each level range. Matriarchal Tolerance
        // cost 4,799 tokens (3,119 with the Ninja Emblem) in 2016: Caress and its upgrade together.
        // The upgrade to Tolerance adds Childhood Memories, the Mother's Day back item of 2011.
        'pkg_mothersday' => [
            'title' => "Mother's Day Skill Package",
            'event' => 'mothersday2016',
            'info' => "Kinjutsu of a mother's love: learn one, then upgrade it for less. Ninja Emblem users get 35% off.",
            'cols' => 2,   // wide cards: an upgrade's lines (level, the jutsu it needs, its gift, prices) fit
            'tabs' => [
                'kinjutsu' => ['label' => 'Kinjutsu', 'cards' => [
                    ['items' => ['skill674'], 'tokens' => [1499, 975]],
                    ['items' => ['skill675'], 'requires' => ['skill674'], 'replaces' => ['skill674'], 'tokens' => [900, 585]],
                    ['items' => ['skill676'], 'tokens' => [2999, 1949]],
                    ['items' => ['skill677', 'back242'], 'requires' => ['skill676'], 'replaces' => ['skill676'], 'tokens' => [1800, 1170]],
                ]],
            ],
        ],
        // Soccer Fever's Package menu (soccerfever_mainmenu_2018, calendar offer.soccer_packages):
        // the wolf of its Pet Package button is Striker Wolf (1,000 tokens in the pet data), the red
        // jersey of its Ninja Package button the 2018 NS Football Team Jersey; gold like the Ninja
        // Package of Children's Day 2018, whose menu this one was made from.
        'pkg_soccer' => [
            'title' => 'Soccer Fever Packages',
            'event' => 'offer.soccer_packages',
            'info' => 'Cheer for your team with the Soccer Fever pet and jerseys.',
            'tabs' => [
                'pet' => ['label' => 'Pet Package', 'cards' => [
                    ['items' => ['pet227'], 'tokens' => [1000, 700]],
                ]],
                'ninja' => ['label' => 'Ninja Package', 'cards' => [
                    ['items' => [['set2544'], ['set2545']], 'gold' => 3000000],
                    ['items' => [['set2568'], ['set2569']], 'gold' => 3000000],
                ]],
            ],
        ],
        // The Anniversary Festival's set packages (Ninja Sage game_data anniv2025.set_package, at its
        // prices): Samurai Armor with the Hannya Mask for gold; Advanced Samurai Armor with its hair,
        // the Sengoku Flag, the Samurai Dragon Fan and the Inari Fox for tokens (Ninja Sage's
        // set_1032 / hair_271 / set_1028 / hair_2278 / back_522 / wpn_1099 / pet_inarifox; costumes
        // and hair follow the ninja's gender). Opened from the Anniversary menu's Package button.
        'pkg_anniversary' => [
            'title' => 'Anniversary Set Packages',
            'event' => 'gj.ev_anniversary',
            'info' => 'Samurai sets for the Anniversary Festival, this festival only.',
            'cols' => 2,
            'tabs' => [
                'sets' => ['label' => 'Set Packages', 'cards' => [
                    ['items' => ['set1968', 'hair601'], 'gold' => 2000000],
                    ['items' => ['set1960', 'hair24556', 'back522', 'wpn1099', 'pet149'], 'tokens' => [4499, 4499]],
                ]],
            ],
        ],
    ],

    // Mysterious Merchant (limited_package_store_2018, SkillPackageLimit.*): the running
    // "offer.merchant" event sells one stock; the stocks rotate, one per occurrence. The
    // event's params.stock (edited in the admin panel) replaces this default list.
    //   One jutsu, or an upgrade line of 2-4 where each step needs and replaces the one before.
    //   free / emblem: token prices; the panel shows the emblem discount of the first item.
    'merchant' => [
        ['items' => [['skill' => 'skill378', 'free' => 1500, 'emblem' => 1200], ['skill' => 'skill379', 'free' => 1000, 'emblem' => 800], ['skill' => 'skill380', 'free' => 1000, 'emblem' => 800], ['skill' => 'skill381', 'free' => 1500, 'emblem' => 1200]]],
        ['items' => [['skill' => 'skill702', 'free' => 1500, 'emblem' => 1200], ['skill' => 'skill703', 'free' => 1000, 'emblem' => 800]]],
        ['items' => [['skill' => 'skill724', 'free' => 1500, 'emblem' => 1200], ['skill' => 'skill725', 'free' => 1000, 'emblem' => 800]]],
        ['items' => [['skill' => 'skill743', 'free' => 1500, 'emblem' => 1200], ['skill' => 'skill744', 'free' => 1000, 'emblem' => 800]]],
        ['items' => [['skill' => 'skill747', 'free' => 1500, 'emblem' => 1200], ['skill' => 'skill748', 'free' => 1000, 'emblem' => 800]]],
    ],

];
