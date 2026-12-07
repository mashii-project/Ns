<?php

namespace App\Http\Controllers\Social;

use App\Giveaways\TokenGiveawayJoin;
use App\Http\Controllers\Controller;
use App\Social\DiscordCommands;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Discord's "Interactions Endpoint URL" (the application's General Information page): slash commands
 * and the giveaways' Join button arrive here signed with the application's Ed25519 key; anything not
 * signed is refused.
 */
class DiscordInteractionsController extends Controller
{
    public function __invoke(Request $request): JsonResponse
    {
        $key = (string) config('social.discord.public_key');
        if (!self::signed($key, (string) $request->header('X-Signature-Ed25519'), (string) $request->header('X-Signature-Timestamp'), $request->getContent())) {
            return response()->json(['error' => 'invalid request signature'], 401);
        }

        $interaction = (array) $request->json()->all();
        $type = (int) ($interaction['type'] ?? 0);
        if ($type === 1) {   // Discord checking the address
            return response()->json(['type' => 1]);
        }
        $discordId = (string) ($interaction['member']['user']['id'] ?? $interaction['user']['id'] ?? '');
        $customId = $interaction['data']['custom_id'] ?? '';
        if ($type === 3 && is_string($customId) && TokenGiveawayJoin::handles($customId)) {   // a giveaway's Join button
            $guild = $interaction['guild_id'] ?? null;
            $data = TokenGiveawayJoin::click($customId, $discordId, is_string($guild) ? $guild : null);

            return response()->json(['type' => 4, 'data' => $data + ['allowed_mentions' => ['parse' => []]]]);
        }
        if ($type !== 2) {
            return response()->json(['type' => 4, 'data' => ['content' => 'This is not known.', 'flags' => 64]]);
        }

        $data = DiscordCommands::answer((string) ($interaction['data']['name'] ?? ''), (array) ($interaction['data']['options'] ?? []),
            $discordId, isset($interaction['guild_id']) ? (string) $interaction['guild_id'] : null);

        return response()->json(['type' => 4, 'data' => $data + ['allowed_mentions' => ['parse' => []]]]);
    }

    private static function signed(string $key, string $signature, string $timestamp, string $body): bool
    {
        if (!preg_match('/^[a-f0-9]{64}$/', $key) || !preg_match('/^[a-f0-9]{128}$/', $signature) || !ctype_digit($timestamp)) {
            return false;
        }
        if (abs(time() - (int) $timestamp) > 300) {
            return false;
        }

        return sodium_crypto_sign_verify_detached(hex2bin($signature), $timestamp . $body, hex2bin($key));
    }
}
