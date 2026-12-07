<?php

/*
 * The app shells (App\Support\ClientReleases): the Windows launcher and the Android app open the
 * live website; iPhone and iPad add the website to the home screen (PWA). Each platform is set in
 * the admin panel (Site Settings, Downloads). A shell asks GET /api/client/version which version is
 * current; the answer is signed with the release key (storage/app/private/client-release.pem, made
 * by php artisan client:key) and a shell below min_version must update before it plays.
 */
return [
    'windows' => [
        'enabled' => false,
        'version' => '',
        'min_version' => '',
        'file' => '',    // uploaded file on the public disk (downloads/...)
        'url' => '',     // or an address on the official domain
        'sha256' => '',
        'size' => 0,
        'notes' => '',
    ],
    'android' => [
        'enabled' => false,
        'version' => '',
        'min_version' => '',
        'file' => '',
        'url' => '',
        'sha256' => '',
        'size' => 0,
        'notes' => '',
    ],
    // The "Add to Home Screen" steps for iPhone and iPad.
    'ios' => ['enabled' => true],

    'key' => storage_path('app/private/client-release.pem'),
];
