<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use App\Support\NewsArt;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/**
 * A news post on the website. The body is Markdown; raw HTML in it is
 * stripped when rendered, so a staff account cannot inject scripts.
 */
class NewsPost extends Model
{
    use UsesWebsiteDatabase;

    protected $fillable = ['title', 'slug', 'server', 'summary', 'body', 'image_path', 'is_pinned', 'published_at', 'mail', 'share'];

    protected function casts(): array
    {
        return [
            'is_pinned' => 'boolean',
            'published_at' => 'datetime',
            'mailed_at' => 'datetime',
            'share' => 'boolean',
        ];
    }

    protected static function booted(): void
    {
        static::saving(function (NewsPost $post) {
            if (blank($post->slug)) {
                $post->slug = static::uniqueSlug($post->title, $post->id);
            }
        });
    }

    public static function uniqueSlug(string $title, ?int $ignoreId = null): string
    {
        $base = Str::slug(Str::limit($title, 150, '')) ?: 'post';
        $slug = $base;
        for ($i = 2; static::where('slug', $slug)->when($ignoreId, fn ($q) => $q->whereKeyNot($ignoreId))->exists(); $i++) {
            $slug = $base . '-' . $i;
        }

        return $slug;
    }

    /** Where the post was shared (the Discord news channel): App\Social\Social. */
    public function shares(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(SocialShare::class);
    }

    public function author(): BelongsTo
    {
        return $this->belongsTo(User::class, 'author_id');
    }

    /** Posts visitors may see: published, and not scheduled for later. */
    public function scopePublished(Builder $query): Builder
    {
        return $query->whereNotNull('published_at')->where('published_at', '<=', now());
    }

    /** Posts for one game server: its own and those for every server ("all"). */
    public function scopeForServer(Builder $query, string $server): Builder
    {
        return $query->whereIn('server', ['all', $server]);
    }

    /** "Classic" / "Sage", or null for posts about every server. */
    public function serverLabel(): ?string
    {
        return $this->server && $this->server !== 'all' ? (string) config("genjutsu.servers.{$this->server}.name", $this->server) : null;
    }

    public function isPublished(): bool
    {
        return $this->published_at !== null && $this->published_at->lte(now());
    }

    public function bodyHtml(): string
    {
        return Str::markdown($this->body ?? '', [
            'html_input' => 'strip',
            'allow_unsafe_links' => false,
            'max_nesting_level' => 20,
        ]);
    }

    /** Short text for the news list. */
    public function excerpt(int $length = 160): string
    {
        $text = filled($this->summary) ? $this->summary : strip_tags($this->bodyHtml());

        return Str::limit(trim(preg_replace('/\s+/u', ' ', html_entity_decode($text, ENT_QUOTES | ENT_HTML5))), $length);
    }

    /**
     * The whole post for Discord (its Markdown works there): up to $length characters, cut at a
     * paragraph with a link to the full post when it is longer.
     */
    public function discordText(int $length = 3900): string
    {
        $body = trim(str_replace("\r\n", "\n", (string) $this->body));
        if ($body === '') {
            return $this->excerpt(350);
        }
        if (mb_strlen($body) > $length) {
            $cut = mb_substr($body, 0, $length - 80);
            $at = mb_strrpos($cut, "\n\n");
            $body = rtrim($at !== false && $at > $length / 3 ? mb_substr($cut, 0, $at) : $cut)
                . "\n\n[Read the full post](" . route('site.news.show', $this->slug) . ')';
        }

        return $body;
    }

    /** The whole post as plain text with its line breaks (the RSS feed Facebook is posted from). */
    public function plainText(int $length = 4000): string
    {
        $text = str_replace(["\r\n", '**', '__'], ["\n", '', ''], (string) $this->body);
        $text = (string) preg_replace('/^\s*[-*] /m', '• ', $text);
        $text = (string) preg_replace('/\[([^\]]+)\]\(([^)\s]+)\)/', '$1 ($2)', $text);
        $text = trim((string) preg_replace("/\n{3,}/", "\n\n", $text));
        $lead = trim((string) $this->summary);   // the summary leads, as on the news page
        if ($lead !== '' && !str_starts_with($text, $lead)) {
            $text = trim($lead . "\n\n" . $text);
        }

        return $text === '' ? $this->excerpt(300) : Str::limit($text, $length);
    }

    /** The uploaded picture, else a cover made from the game's art for the post's topic. */
    public function imageUrl(): string
    {
        return $this->image_path
            ? Storage::disk('public')->url($this->image_path)
            : asset(NewsArt::coverFor($this->source_key, $this->title . ' ' . $this->summary));
    }
}
