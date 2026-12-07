<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Support\ClientReleases;
use App\Support\Device;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

/**
 * The Download page (the Windows launcher, the Android app, the iPhone and iPad steps) and the
 * app shells' version check. Playing in the browser stays the main way in.
 */
class DownloadController extends Controller
{
    public function page(Request $request): View
    {
        return view('site.download', [
            'windows' => ClientReleases::get('windows'),
            'android' => ClientReleases::get('android'),
            'ios' => (bool) config('downloads.ios.enabled'),
            // the visitor's own platform stands out
            'pick' => Device::isAndroid($request) ? 'android' : (Device::isApple($request) ? 'ios' : (Device::isMobile($request) ? null : 'windows')),
        ]);
    }

    /** GET /api/client/version?platform=windows|android: the current release, signed (no session). */
    public function version(Request $request): JsonResponse
    {
        $platform = (string) $request->query('platform', '');
        $manifest = isset(ClientReleases::PLATFORMS[$platform]) ? ClientReleases::manifest($platform) : null;

        return response()->json($manifest ?? ['error' => 'This app is not offered.'], $manifest ? 200 : 404)
            ->header('Cache-Control', 'no-store');
    }
}
