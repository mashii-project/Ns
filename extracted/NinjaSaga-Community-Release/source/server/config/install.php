<?php

// The installer wizard (App\Install, /install) that sets up a fresh upload of the server.
return [

    // The newest PHP security release known when this build was made (php.net). Older PHP is
    // refused. When php.net can be reached, a branch with a newer release is refused too, and a
    // newer branch is pointed out: the server always runs the newest PHP.
    'php_min' => '8.6.0',
    'php_feed' => 'https://www.php.net/releases/index.php?json&version=%s',

    // PHP extensions the game server needs.
    'extensions' => ['pdo_mysql', 'mbstring', 'openssl', 'sodium', 'curl', 'fileinfo', 'gd', 'intl', 'zip', 'bcmath', 'ctype', 'tokenizer', 'xml', 'dom'],

    // Recommended (sessions, cache and queues run on Redis in production).
    'recommended_extensions' => ['redis'],

    // MySQL server version the game's tables need (JSON columns, utf8mb4).
    'mysql_min' => '8.0.0',

    // Where the wizard keeps its state until it is done (never served: storage/).
    'dir' => 'app/install',
];
