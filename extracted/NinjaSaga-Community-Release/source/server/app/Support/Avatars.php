<?php

namespace App\Support;

use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use RuntimeException;

/**
 * Profile photos. Nothing of the upload is kept as it came: the type is read from the file's
 * first bytes (JPEG, PNG, WebP), the size is checked before decoding, and the picture is drawn
 * again as a fresh 512x512 WebP (no EXIF, nothing hidden) under a random name. The same picture
 * cannot be used by two accounts. Served from MEDIA_URL (an image-only address) when set.
 */
final class Avatars
{
    private const MAX_BYTES = 2 * 1024 * 1024;
    private const MAX_SIDE = 2000;
    private const SIZE = 512;

    /** @throws RuntimeException with a message for the player */
    public static function store(User $user, UploadedFile $file): void
    {
        $bytes = @file_get_contents((string) $file->getRealPath(), false, null, 0, self::MAX_BYTES + 1);
        if (!is_string($bytes) || $bytes === '' || strlen($bytes) > self::MAX_BYTES) {
            throw new RuntimeException('The picture must be 2 MB or smaller.');
        }
        if (!self::knownType($bytes)) {
            throw new RuntimeException('Use a JPEG, PNG or WebP picture.');
        }
        $size = @getimagesizefromstring($bytes);
        if (!$size || $size[0] < 32 || $size[1] < 32 || $size[0] > self::MAX_SIDE || $size[1] > self::MAX_SIDE) {
            throw new RuntimeException('The picture must be between 32 and ' . self::MAX_SIDE . ' pixels wide and high.');
        }
        $hash = hash('sha256', $bytes);
        if (User::where('avatar_hash', $hash)->where('id', '!=', $user->id)->exists()) {
            throw new RuntimeException('This picture is already used by another account.');
        }

        $src = @imagecreatefromstring($bytes);
        if ($src === false) {
            throw new RuntimeException('This picture could not be read. Please try another one.');
        }
        $w = imagesx($src);
        $h = imagesy($src);
        $side = min($w, $h);
        $dst = imagecreatetruecolor(self::SIZE, self::SIZE);
        imagealphablending($dst, false);
        imagesavealpha($dst, true);
        imagecopyresampled($dst, $src, 0, 0, intdiv($w - $side, 2), intdiv($h - $side, 2), self::SIZE, self::SIZE, $side, $side);
        ob_start();
        imagewebp($dst, null, 85);
        $webp = (string) ob_get_clean();
        imagedestroy($src);
        imagedestroy($dst);

        $name = Str::uuid()->toString() . '.webp';
        Storage::disk('public')->put("avatars/$name", $webp);
        $old = $user->avatar;
        $user->forceFill(['avatar' => $name, 'avatar_hash' => $hash])->save();
        if ($old) {
            Storage::disk('public')->delete('avatars/' . basename($old));
        }
    }

    public static function remove(User $user): void
    {
        if ($user->avatar) {
            Storage::disk('public')->delete('avatars/' . basename($user->avatar));
        }
        $user->forceFill(['avatar' => null, 'avatar_hash' => null])->save();
    }

    private static function knownType(string $b): bool
    {
        return str_starts_with($b, "\xFF\xD8\xFF")
            || str_starts_with($b, "\x89PNG\r\n\x1A\n")
            || (substr($b, 0, 4) === 'RIFF' && substr($b, 8, 4) === 'WEBP');
    }

    public static function url(?string $name): string
    {
        if (!$name || !preg_match('/^[0-9a-f-]{36}\.webp$/', $name)) {
            return asset('img/avatar.svg');
        }
        $base = rtrim((string) config('genjutsu.media_url'), '/');

        return ($base !== '' ? $base : rtrim(asset('storage'), '/')) . '/avatars/' . $name;
    }
}
