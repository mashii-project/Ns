<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Three default news summaries were written with a dash ("for tokens — limited per account"): the
 * owner wants no such sentences anywhere. Published posts and the calendar's news texts get the
 * plain wording of config/events.php; texts edited by hand stay as they are.
 */
return new class extends Migration
{
    private const FIX = [
        'This weekend a rare boss waits in the Hunting House — free to fight.' => 'This weekend a rare boss waits in the Hunting House, free to fight.',
        'New costumes, weapons and jutsu for tokens — limited per account.' => 'New costumes, weapons and jutsu for tokens, limited per account.',
        'Spooky costumes, weapons and jutsu — only until early November.' => 'Spooky costumes, weapons and jutsu, only until early November.',
    ];

    public function up(): void
    {
        foreach (DB::table('news_posts')->get(['id', 'title', 'summary', 'body']) as $post) {
            $new = [];
            foreach (['title', 'summary', 'body'] as $f) {
                $text = strtr((string) $post->$f, self::FIX);
                if ($text !== (string) $post->$f) {
                    $new[$f] = $text;
                }
            }
            if ($new) {
                DB::table('news_posts')->where('id', $post->id)->update($new);
            }
        }

        foreach (DB::connection('classic')->table('game_events')->get(['id', 'params']) as $row) {
            $params = (string) $row->params;
            $json = json_decode($params, true);
            if (!is_array($json) || !isset($json['news']) || !is_array($json['news'])) {
                continue;
            }
            $news = array_map(fn ($v) => is_string($v) ? strtr($v, self::FIX) : $v, $json['news']);
            if ($news !== $json['news']) {
                $json['news'] = $news;
                DB::connection('classic')->table('game_events')->where('id', $row->id)->update(['params' => json_encode($json, JSON_UNESCAPED_UNICODE)]);
            }
        }
    }

    public function down(): void
    {
        // the dash sentences are not brought back
    }
};
