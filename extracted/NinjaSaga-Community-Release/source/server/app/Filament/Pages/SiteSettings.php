<?php

namespace App\Filament\Pages;

use App\Mail\AccountActionMail;
use App\Models\User;
use App\Support\ClientReleases;
use App\Support\Settings;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Tabs;
use Filament\Schemas\Components\Tabs\Tab;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Facades\Mail;

/**
 * Website and service settings: e-mail, captcha, payments, downloads,
 * community links and game options. Super-admins only. Values are stored
 * encrypted and override the .env file.
 */
class SiteSettings extends Page
{
    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedAdjustmentsHorizontal;

    protected static ?string $navigationLabel = 'Site Settings';

    protected static string|\UnitEnum|null $navigationGroup = 'Settings';

    protected static ?int $navigationSort = -10;

    protected static ?string $title = 'Site Settings';

    protected string $view = 'filament.pages.site-settings';

    /** @var array<string, mixed> */
    public ?array $data = [];

    public static function canAccess(): bool
    {
        return auth()->user()?->hasRoleAtLeast(User::ROLE_SUPERADMIN) ?? false;
    }

    /** Form field name for a setting key ("mail.from_address" → "mail__from_address"). */
    private static function field(string $key): string
    {
        return str_replace('.', '__', $key);
    }

    public function mount(): void
    {
        $state = [];
        foreach (Settings::DEFINITIONS as $key => $def) {
            // Secrets are never sent back to the browser.
            $state[self::field($key)] = Settings::isSecret($key) ? '' : config($def['config']);
        }
        $this->form->fill($state);
    }

    private function secretInput(string $key, string $label): Forms\Components\TextInput
    {
        $saved = Settings::has($key);
        $inEnv = !$saved && filled(config(Settings::DEFINITIONS[$key]['config']));

        return Forms\Components\TextInput::make(self::field($key))
            ->label($label)
            ->password()
            ->revealable()
            ->autocomplete('new-password')
            ->maxLength(500)
            ->placeholder($saved ? '•••••••• saved (leave empty to keep it)' : ($inEnv ? '•••••••• set in .env (leave empty to keep it)' : 'Not set'));
    }

    /** One app shell's release: on/off, versions, the file (or a link) and what is new. */
    private function releaseSection(string $p, string $label, array $extensions): Section
    {
        $version = '/^\d{1,4}\.\d{1,4}\.\d{1,4}$/';

        return Section::make($label)->columns(3)->schema([
            Forms\Components\Toggle::make(self::field("downloads.$p.enabled"))->label('Offer it')->inline(false)
                ->helperText('Off: the Download page leaves it out.'),
            Forms\Components\TextInput::make(self::field("downloads.$p.version"))->label('Version')
                ->regex($version)->placeholder('1.0.0'),
            Forms\Components\TextInput::make(self::field("downloads.$p.min_version"))->label('Minimum version')
                ->regex($version)->placeholder('1.0.0')->helperText('Older apps must update first.'),
            Forms\Components\FileUpload::make(self::field("downloads.$p.file"))->label('File')
                ->disk('public')->directory('downloads')->maxSize(204800)
                ->rules(['extensions:' . implode(',', $extensions)])
                ->getUploadedFileNameForStorageUsing(fn ($file): string => 'Genjutsu-' . $p . '-' . now()->format('YmdHis') . '.' . strtolower($file->getClientOriginalExtension()))
                ->helperText(fn (): string => filled(config("downloads.$p.sha256"))
                    ? 'SHA-256 ' . config("downloads.$p.sha256") . ', ' . ClientReleases::size((int) config("downloads.$p.size")) . '.'
                    : 'Its SHA-256 and size are measured on save.')
                ->columnSpanFull(),
            Forms\Components\TextInput::make(self::field("downloads.$p.url"))->label('Or a link to the file')
                ->url()->maxLength(300)->columnSpan(2)->helperText('Only used when no file is uploaded.'),
            Forms\Components\TextInput::make(self::field("downloads.$p.sha256"))->label('SHA-256 of the linked file')
                ->regex('/^[a-fA-F0-9]{64}$/'),
            Forms\Components\Textarea::make(self::field("downloads.$p.notes"))->label('What is new')
                ->rows(2)->maxLength(500)->columnSpanFull(),
        ]);
    }

    /** One mail provider: on/off, its place in the order, its daily limit, then its own fields. */
    private function providerSection(string $name, string $label, string $help, array $fields): Section
    {
        return Section::make($label)->description($help)->compact()->columns(3)->schema(array_merge([
            Forms\Components\Toggle::make(self::field("mail.$name.enabled"))->label('On')->inline(false),
            Forms\Components\TextInput::make(self::field("mail.$name.order"))->label('Order')->numeric()->minValue(1)->maxValue(9)->required(),
            Forms\Components\TextInput::make(self::field("mail.$name.daily"))->label('Daily limit')->numeric()->minValue(0)->maxValue(10000000)->required()
                ->helperText('0 = none'),
        ], $fields));
    }

    private function walletInput(string $key): Forms\Components\TextInput
    {
        return Forms\Components\TextInput::make(self::field($key))
            ->label('Payout wallet: USDC on Polygon')
            ->placeholder('0x...')
            ->maxLength(42)
            ->autocomplete('off')
            ->helperText('A wallet you control (not an exchange deposit address).')
            ->rules([fn (): \Closure => function (string $attribute, $value, \Closure $fail) {
                if (filled($value) && !\App\Payments\CardGateway::validWallet((string) $value)) {
                    $fail('Enter a Polygon wallet address: 0x followed by 40 letters or digits (not the USDC token address).');
                }
            }]);
    }

    public function form(Schema $schema): Schema
    {
        return $schema
            ->statePath('data')
            ->components([
                Tabs::make('settings')->persistTabInQueryString()->tabs([
                    Tab::make('Email')->icon(Heroicon::OutlinedEnvelope)->schema([
                        Section::make('Sender')
                            ->description('Account e-mails (verification, password resets, security notices) and news e-mails come from this address.')
                            ->columns(3)
                            ->schema([
                                Forms\Components\TextInput::make(self::field('mail.from_address'))->label('From address')->email()->placeholder('noreply@genjutsu.cc'),
                                Forms\Components\TextInput::make(self::field('mail.from_name'))->label('From name')->maxLength(60)->placeholder('Genjutsu'),
                                Forms\Components\TextInput::make(self::field('mail.reply_to'))->label('Replies go to')->email()->placeholder('support@genjutsu.cc')
                                    ->helperText('Empty = the From address.'),
                            ]),
                        Section::make('Mail providers')
                            ->description('Tried in order: when one fails or reaches its daily limit, the next one sends. One that fails 3 times in a row rests for 10 minutes. The API providers send from their own servers, so this server\'s address never shows in an e-mail. Settings, Mail shows how each one is doing and sends tests.')
                            ->schema([
                                Grid::make(['default' => 1, 'lg' => 2])->schema([
                                    $this->providerSection('brevo', 'Brevo', 'app.brevo.com: SMTP & API, API keys. The From address must be a sender added in Brevo. Free plan: 300 e-mails a day.', [
                                        $this->secretInput('mail.brevo.key', 'API key')->columnSpanFull(),
                                    ]),
                                    $this->providerSection('mailjet', 'Mailjet', 'app.mailjet.com: Account settings, API key management. The From address must be a sender added in Mailjet. Free plan: 200 e-mails a day.', [
                                        $this->secretInput('mail.mailjet.key', 'API key'),
                                        $this->secretInput('mail.mailjet.secret', 'Secret key'),
                                    ]),
                                    $this->providerSection('resend', 'Resend', 'resend.com: Domains (verify the From domain), then API Keys; sending access is enough. Free plan: 3,000 e-mails a month, 100 a day.', [
                                        $this->secretInput('mail.resend.key', 'API key')->columnSpanFull(),
                                    ]),
                                    $this->providerSection('sendpulse', 'SendPulse', 'sendpulse.com: activate the SMTP service and add the From address, then Settings, API. Free plan: 12,000 e-mails a month, 50 an hour. Account e-mails only: its API cannot carry the unsubscribe link news e-mails need.', [
                                        $this->secretInput('mail.sendpulse.id', 'API ID'),
                                        $this->secretInput('mail.sendpulse.secret', 'API secret'),
                                    ]),
                                    $this->providerSection('smtp', 'SMTP relay', 'Any SMTP server. Most of them write this server\'s address into each e-mail, so keep it last or off. With no provider on, mail goes straight through this server.', [
                                        Forms\Components\TextInput::make(self::field('mail.host'))->label('SMTP host')->placeholder('smtp.example.com')->maxLength(190),
                                        Forms\Components\TextInput::make(self::field('mail.port'))->label('Port')->numeric()->minValue(1)->maxValue(65535)->placeholder('587'),
                                        Forms\Components\TextInput::make(self::field('mail.username'))->label('Username')->maxLength(190)->autocomplete('off'),
                                        $this->secretInput('mail.password', 'Password'),
                                        Forms\Components\Select::make(self::field('mail.scheme'))->label('Encryption')->options([
                                            'smtp'  => 'STARTTLS (usually port 587)',
                                            'smtps' => 'SSL/TLS (usually port 465)',
                                        ])->placeholder('Automatic'),
                                    ]),
                                ]),
                            ]),
                        Section::make('News e-mails')
                            ->description('Posts go to players who turned on news e-mails (box at sign-up, Settings). Each post picks: in the daily e-mail, right away, or not at all. Every e-mail has a one-click unsubscribe link.')
                            ->columns(3)
                            ->schema([
                                Forms\Components\Toggle::make(self::field('newsletter.enabled'))->label('Send news e-mails'),
                                Forms\Components\Toggle::make(self::field('newsletter.auto_posts'))->label('Automatic posts in the daily e-mail')
                                    ->helperText('Event starts, sales and store discounts.'),
                                Forms\Components\TextInput::make(self::field('newsletter.hour'))->label('Daily e-mail at (hour, server time)')->numeric()->minValue(0)->maxValue(23)->required(),
                                Forms\Components\TextInput::make(self::field('newsletter.batch'))->label('E-mails per minute')->numeric()->minValue(1)->maxValue(1000)->required(),
                                Forms\Components\TextInput::make(self::field('newsletter.reserve'))->label('Kept for account e-mails')->numeric()->minValue(0)->maxValue(100000)->required()
                                    ->helperText('Of each provider\'s daily limit: news e-mails stop before it.'),
                            ]),
                    ]),

                    Tab::make('Captcha')->icon(Heroicon::OutlinedShieldCheck)->schema([
                        Section::make('Bot protection on registration and password reset')
                            ->description('Cloudflare Turnstile is recommended (free, no puzzles): Cloudflare dashboard → Turnstile → Add site. Google reCAPTCHA v2 also works.')
                            ->columns(2)
                            ->schema([
                                Forms\Components\Select::make(self::field('captcha.provider'))->label('Provider')->options([
                                    'turnstile' => 'Cloudflare Turnstile',
                                    'recaptcha' => 'Google reCAPTCHA v2',
                                    'none'      => 'Off (local testing only)',
                                ])->required(),
                                Forms\Components\TextInput::make(self::field('captcha.site_key'))->label('Site key')->maxLength(200),
                                $this->secretInput('captcha.secret', 'Secret key'),
                            ]),
                        Section::make('Accounts per network')
                            ->description('How many accounts one IP address may create. Players behind one router share an IP, so keep some room. 0 = no limit. Users list → "Same network" shows accounts that share an IP.')
                            ->columns(2)
                            ->schema([
                                Forms\Components\TextInput::make(self::field('signup.per_ip_day'))->label('Per day')->numeric()->minValue(0)->maxValue(100)->required(),
                                Forms\Components\TextInput::make(self::field('signup.per_ip_month'))->label('Per 30 days')->numeric()->minValue(0)->maxValue(500)->required(),
                                Forms\Components\TextInput::make(self::field('signup.per_device_day'))->label('Per browser, per day')->numeric()->minValue(0)->maxValue(100)
                                    ->helperText('Accounts one browser may create. 0 = no limit.'),
                                Forms\Components\TextInput::make(self::field('signup.per_device_total'))->label('Per browser, in total')->numeric()->minValue(0)->maxValue(500),
                                Forms\Components\TagsInput::make(self::field('signup.blocked_domains'))->label('Blocked e-mail domains')->columnSpanFull()
                                    ->helperText('Throwaway e-mail services refused at sign-up, on top of the built-in list.'),
                                Forms\Components\TextInput::make(self::field('accounts.inactive_days'))->label('Remove unused accounts after (days)')->numeric()->minValue(0)->maxValue(3650)
                                    ->helperText('No sign-in on the website or in the game for this long: the account and its ninjas are removed, after a warning e-mail. 0 = never.'),
                                Forms\Components\Toggle::make(self::field('accounts.keep_payers'))->label('Keep accounts that bought tokens')
                                    ->helperText('Staff and resellers are always kept.'),
                            ]),
                    ]),

                    Tab::make('Payments')->icon(Heroicon::OutlinedCreditCard)->schema([
                        Section::make('Crypto (NOWPayments)')
                            ->description('Every coin switched on in your NOWPayments account is offered, paid on our own page (players never see NOWPayments). In the NOWPayments dashboard create an API key and an IPN secret, and set the IPN callback URL shown below.')
                            ->columns(2)
                            ->schema([
                                Forms\Components\Toggle::make(self::field('nowpayments.enabled'))->label('Accept crypto payments')->inline(false),
                                Forms\Components\Toggle::make(self::field('nowpayments.sandbox'))->label('Sandbox (test) mode')->inline(false)
                                    ->helperText('Use the sandbox API while testing; turn off for real payments.'),
                                $this->secretInput('nowpayments.api_key', 'API key'),
                                $this->secretInput('nowpayments.ipn_secret', 'IPN secret'),
                                Forms\Components\Placeholder::make('nowpayments_ipn_url')->label('IPN callback URL')
                                    ->content(rtrim((string) config('app.url'), '/') . '/payments/nowpayments/ipn')->columnSpanFull(),
                            ]),
                        Section::make('Cards and wallets (Visa, Mastercard, PayPal, Apple Pay, Google Pay...)')
                            ->description('Players pay on the page of the method they pick. PayGate.to is tried first; when it fails or does not answer within 5 seconds, Card2Crypto takes over without the player noticing. Payouts arrive as USDC on Polygon in the wallets below. Payments → Payment health shows how each one is doing.')
                            ->columns(3)
                            ->schema([
                                Forms\Components\Toggle::make(self::field('card.enabled'))->label('Accept card and wallet payments')->inline(false),
                                Forms\Components\Toggle::make(self::field('card.paused'))->label('Pause them for now')->inline(false)
                                    ->helperText('Players see the notice below and pay with crypto. It also shows by itself while no gateway answers.'),
                                Forms\Components\TextInput::make(self::field('card.min_paid_percent'))->label('Accept from (% of the price)')
                                    ->numeric()->integer()->minValue(30)->maxValue(100)
                                    ->helperText('The method\'s fees come off the payment. 60 is the gateways\' own default; less goes to Needs attention.'),
                                Forms\Components\Textarea::make(self::field('card.notice'))->label('Notice while paused')->rows(2)->maxLength(300)->columnSpanFull()
                                    ->placeholder('Card and PayPal payments are taking a short break. Please pay with crypto for now; they will be back soon.'),
                                Forms\Components\TextInput::make(self::field('card.min_level'))->label('Ninja level needed')
                                    ->numeric()->integer()->minValue(0)->maxValue(100)
                                    ->helperText('Stops stolen cards on fresh accounts. 0 = none.'),
                                Forms\Components\TextInput::make(self::field('card.daily_limit'))->label('Card payments per account per day')
                                    ->numeric()->integer()->minValue(0)->maxValue(100)->helperText('0 = no limit.'),
                                Forms\Components\CheckboxList::make(self::field('card.disabled_methods'))->label('Switched off methods')
                                    ->options(collect(\App\Payments\CardMethods::ALL)->map(fn (array $m) => $m['label'])->all())
                                    ->columns(4)->columnSpanFull()
                                    ->helperText('Each method shows only in its countries, from its minimum price and while a gateway offers it.'),
                            ]),
                        Section::make('PayGate.to (tried first)')
                            ->columns(2)
                            ->schema([
                                Forms\Components\Toggle::make(self::field('paygate.enabled'))->label('Use PayGate.to')->inline(false),
                                $this->walletInput('paygate.wallet'),
                            ]),
                        Section::make('Card2Crypto (when PayGate.to does not answer)')
                            ->columns(2)
                            ->schema([
                                Forms\Components\Toggle::make(self::field('card2crypto.enabled'))->label('Use Card2Crypto')->inline(false),
                                $this->walletInput('card2crypto.wallet'),
                            ]),
                    ]),

                    Tab::make('Resellers')->icon(Heroicon::OutlinedBuildingStorefront)->schema([
                        Section::make('Resellers (gift cards)')
                            ->description('Approved players buy Store packages as gift cards with a cart (crypto or card) and sell them their own way. Buyers see them in the Store with their contact and payment methods, then redeem the card on Redeem Code. Limited-time (event) packages are never sold to resellers. Applications, discount codes and the audit log are under Resellers in the menu.')
                            ->columns(3)
                            ->schema([
                                Forms\Components\Toggle::make(self::field('resellers.enabled'))->label('Resellers on')->inline(false)
                                    ->helperText('Shows the Resellers page, the panel and the resellers in the Store.'),
                                Forms\Components\TextInput::make(self::field('resellers.first_stock_limit'))->label('Unsold cards a new reseller may hold')
                                    ->numeric()->integer()->minValue(1)->maxValue(10000)->helperText('Grows with sales; set one reseller\'s own limit on its row.'),
                                Forms\Components\TextInput::make(self::field('resellers.max_discount'))->label('Highest discount (%)')
                                    ->numeric()->integer()->minValue(0)->maxValue(90),
                                Forms\Components\TagsInput::make(self::field('resellers.sales_tiers'))->label('Discount by cards sold')->columnSpanFull()
                                    ->placeholder('sales:percent')
                                    ->helperText('Each entry is cards sold, a colon and the percent, e.g. 0:10, 25:15, 75:20, 200:25, 500:30. A card counts as sold when a player redeems it.'),
                            ]),
                        Section::make('Checks')->columns(2)->schema([
                            Forms\Components\TextInput::make(self::field('resellers.auto_reject_below'))->label('Turn down below score')
                                ->numeric()->integer()->minValue(0)->maxValue(100),
                            Forms\Components\TextInput::make(self::field('resellers.auto_approve_from'))->label('Approve from score')
                                ->numeric()->integer()->minValue(0)->maxValue(101)->helperText('101 = staff decide every application.'),
                        ]),
                    ]),

                    Tab::make('Community')->icon(Heroicon::OutlinedUserGroup)->schema([
                        Section::make('Links in the website header')->columns(3)->schema([
                            Forms\Components\TextInput::make(self::field('social.discord'))->label('Discord invite')->url()->maxLength(300),
                            Forms\Components\TextInput::make(self::field('social.facebook'))->label('Facebook page')->url()->maxLength(300),
                            Forms\Components\TextInput::make(self::field('social.group'))->label('Community group')->url()->maxLength(300),
                        ]),
                        Section::make('Sharing news')
                            ->description('Published news goes to the Discord news channel by itself and into the news RSS feed (/news/rss.xml), which Zapier posts on the Facebook Page (each post can turn it off). A failed Discord share is tried 3 times, then shows on System status.')
                            ->columns(2)->schema([
                                Forms\Components\Toggle::make(self::field('share.enabled'))->label('Share news posts'),
                                Forms\Components\Toggle::make(self::field('share.auto_posts'))->label('Share automatic posts too')
                                    ->helperText('Event starts, sales, season results.'),
                            ]),
                        Section::make('Discord')
                            ->description('News webhook: the news channel, Edit Channel, Integrations, Webhooks, New Webhook, Copy Webhook URL. The rest comes from discord.com/developers (your application): General Information (Application ID, Public Key), Bot (token), OAuth2 (Client Secret); Server and role IDs with Developer Mode on (right click, Copy ID).')
                            ->columns(2)->schema([
                                $this->secretInput('discord.news_webhook', 'News channel webhook')->columnSpanFull()
                                    ->rules([fn (): \Closure => function (string $attribute, $value, \Closure $fail) {
                                        if (filled($value) && !\App\Social\DiscordNews::validWebhook((string) $value)) {
                                            $fail('Paste the whole webhook address: https://discord.com/api/webhooks/...');
                                        }
                                    }]),
                                Forms\Components\Toggle::make(self::field('discord.news_everyone'))->label('Ping @everyone with each news post')->columnSpanFull(),
                                Forms\Components\TextInput::make(self::field('discord.app_id'))->label('Application ID')->maxLength(25)->regex('/^\d*$/'),
                                Forms\Components\TextInput::make(self::field('discord.public_key'))->label('Public key')->maxLength(64)->regex('/^[a-f0-9]*$/'),
                                $this->secretInput('discord.bot_token', 'Bot token'),
                                $this->secretInput('discord.client_secret', 'OAuth2 client secret'),
                                Forms\Components\TextInput::make(self::field('discord.guild_id'))->label('Server ID')->maxLength(25)->regex('/^\d*$/'),
                                Forms\Components\TextInput::make(self::field('discord.linked_role'))->label('Role for linked players (ID)')->maxLength(25)->regex('/^\d*$/'),
                                Forms\Components\TextInput::make(self::field('discord.emblem_role'))->label('Role for emblem players (ID)')->maxLength(25)->regex('/^\d*$/'),
                                Forms\Components\TextInput::make(self::field('discord.link_reward'))->label('Reward for linking (once)')->maxLength(200)
                                    ->regex('/^[A-Za-z0-9_%]*(,[A-Za-z0-9_%]+)*$/')->helperText('Reward ids as in game mail, comma separated (gold_20000, item635_3).'),
                                Forms\Components\TextInput::make(self::field('discord.daily_reward'))->label('Daily reward while linked')->maxLength(200)
                                    ->regex('/^[A-Za-z0-9_%]*(,[A-Za-z0-9_%]+)*$/')->helperText('Empty = no daily reward.'),
                            ]),
                        Section::make('Token giveaways')
                            ->description('The bot posts giveaways in this channel; players join with a button and the winners get Tokens by themselves. The bot needs View Channel, Send Messages and Embed Links there. Staff can add giveaways under Website, Giveaways.')
                            ->columns(4)->schema([
                                Forms\Components\Toggle::make(self::field('giveaways.enabled'))->label('Giveaways on')->inline(false)
                                    ->helperText('Off: nothing opens or draws; the website page is hidden.'),
                                Forms\Components\TextInput::make(self::field('giveaways.channel_id'))->label('Giveaway channel (ID)')->maxLength(25)->regex('/^\d*$/'),
                                Forms\Components\TextInput::make(self::field('giveaways.min_level'))->label('Ninja level to join')
                                    ->numeric()->integer()->minValue(1)->maxValue(100)->required(),
                                Forms\Components\TextInput::make(self::field('giveaways.min_discord_days'))->label('Discord account age to join (days)')
                                    ->numeric()->integer()->minValue(0)->maxValue(3650)->required(),
                                Forms\Components\TextInput::make(self::field('giveaways.sit_out'))->label('Winners sit out the next N giveaways (players are not told)')
                                    ->numeric()->integer()->minValue(0)->maxValue(52)->required()->helperText('0 = off.'),
                                Forms\Components\Toggle::make(self::field('giveaways.announce'))->label('Announce in the News')->inline(false)
                                    ->helperText('A news post when a giveaway opens, shared like other news.'),
                                Forms\Components\Toggle::make(self::field('giveaways.auto.enabled'))->label('Automatic giveaways, one after another')->inline(false),
                                Forms\Components\TextInput::make(self::field('giveaways.auto.every_days'))->label('Each runs for (days)')
                                    ->numeric()->integer()->minValue(1)->maxValue(14)->required(),
                                Forms\Components\TextInput::make(self::field('giveaways.auto.hour'))->label('Starts at hour (game time)')
                                    ->numeric()->integer()->minValue(0)->maxValue(23)->required(),
                                Forms\Components\TextInput::make(self::field('giveaways.auto.prize_min'))->label('Smallest prize (Tokens)')
                                    ->numeric()->integer()->minValue(1)->maxValue(1000000)->required(),
                                Forms\Components\TextInput::make(self::field('giveaways.auto.prize'))->label('Biggest prize (Tokens)')
                                    ->numeric()->integer()->minValue(1)->maxValue(1000000)->required()
                                    ->helperText('Each giveaway draws its prize between these two; small prizes come much more often than big ones.'),
                                Forms\Components\TextInput::make(self::field('giveaways.auto.winners'))->label('Winners')
                                    ->numeric()->integer()->minValue(1)->maxValue(\App\Giveaways\TokenGiveaways::MAX_WINNERS)->required(),
                                Forms\Components\Toggle::make(self::field('giveaways.emblem.enabled'))->label('Weekly Ninja Emblem giveaway')->inline(false)
                                    ->helperText('One every 7 days, next to the Token ones. Players with the Emblem for good cannot join.'),
                                Forms\Components\TextInput::make(self::field('giveaways.emblem.days'))->label('Emblem days for each winner')
                                    ->numeric()->integer()->minValue(1)->maxValue(90)->required(),
                                Forms\Components\TextInput::make(self::field('giveaways.emblem.winners'))->label('Emblem giveaway winners')
                                    ->numeric()->integer()->minValue(1)->maxValue(\App\Giveaways\TokenGiveaways::MAX_WINNERS)->required(),
                            ]),
                    ]),

                    Tab::make('Downloads')->icon(Heroicon::OutlinedArrowDownTray)->schema([
                        Section::make('The apps')
                            ->description('The Windows launcher and the Android app open the live website, so new content needs no new app. Upload a new app here only when the app itself changes: the Windows launcher installs it by itself at its next start, the Android app offers it. Apps below the minimum version must update before they play. The apps check the version through a signed answer; "php artisan client:key" shows the public key they carry.'),
                        $this->releaseSection('windows', 'Windows launcher', ['exe']),
                        $this->releaseSection('android', 'Android app', ['apk']),
                        Section::make('iPhone and iPad')->schema([
                            Forms\Components\Toggle::make(self::field('downloads.ios.enabled'))->label('Show the Add to Home Screen steps')
                                ->helperText('iPhone and iPad play in Safari; the steps put the game on the home screen like an app.'),
                        ]),
                    ]),

                    Tab::make('Game')->icon(Heroicon::OutlinedClock)->schema([
                        Section::make('Game day and anti-bot limits')->columns(2)->schema([
                            Forms\Components\Select::make(self::field('game.timezone'))->label('Server time zone')
                                ->options(array_combine(timezone_identifiers_list(), timezone_identifiers_list()))
                                ->searchable()->required()
                                ->helperText('Daily resets, login days and the clock on the website use this time zone.'),
                            Forms\Components\TextInput::make(self::field('game.battle_max_per_hour'))->label('Max battles per character per hour')
                                ->numeric()->minValue(0)->maxValue(10000)
                                ->helperText('0 = unlimited. Stops reward-farming bots.'),
                            Forms\Components\Toggle::make(self::field('anticheat.enabled'))->label('Anti-cheat')
                                ->helperText('Records what the server catches and bans by steps (24 hours, 7 days, permanent). Off: nothing is recorded.'),
                            Forms\Components\TextInput::make(self::field('anticheat.ban_score'))->label('Automatic ban score')
                                ->numeric()->minValue(0)->maxValue(100)
                                ->helperText('Weight of signals in 24 hours that bans automatically. 0 = never ban automatically, only record.'),
                        ]),
                        Section::make('Seasonal theme')
                            ->description('The snowy village at Christmas (falling snow, snowy roofs) and the Halloween look, with their music, in the game and on the website. By the date they follow the Event Calendar (Christmas Village, Halloween Village).')
                            ->schema([
                                Forms\Components\Select::make(self::field('season.theme'))->label('Theme')
                                    ->options(\App\Support\Season::options())->required()
                                    ->helperText('"Always" shows a season now, for a preview. Players see a change at their next login.'),
                            ]),
                        Section::make('Market')
                            ->description('Players sell Clan Tournament gear (S36 to S60) to each other for Market Coin; the Bank turns tokens into Market Coin and back (1 to 1). The fee is kept from every sale and leaves the game.')
                            ->columns(4)->schema([
                                Forms\Components\Toggle::make(self::field('market.enabled'))->label('Market open')->inline(false)
                                    ->helperText('Off: no selling, buying or Bank.'),
                                Forms\Components\TextInput::make(self::field('market.fee_percent'))->label('Fee (%)')
                                    ->numeric()->integer()->minValue(0)->maxValue(50)->required(),
                                Forms\Components\TextInput::make(self::field('market.price_min'))->label('Lowest price')
                                    ->numeric()->integer()->minValue(1)->maxValue(99999)->required(),
                                Forms\Components\TextInput::make(self::field('market.price_max'))->label('Highest price')
                                    ->numeric()->integer()->minValue(1)->maxValue(999999)->required(),
                                Forms\Components\TextInput::make(self::field('market.days'))->label('Days on sale')
                                    ->numeric()->integer()->minValue(1)->maxValue(30)->required()
                                    ->helperText('Unsold items go back by mail.'),
                                Forms\Components\TextInput::make(self::field('market.max_listings'))->label('Items on sale per ninja')
                                    ->numeric()->integer()->minValue(1)->maxValue(100)->required(),
                                Forms\Components\TextInput::make(self::field('market.bank_max'))->label('Bank limit per exchange')
                                    ->numeric()->integer()->minValue(1)->maxValue(10000000)->required(),
                                Forms\Components\Toggle::make(self::field('market.block_shared_device'))->label('Block same-device trades')->inline(false)
                                    ->helperText('No trades between accounts used on one device in 30 days.'),
                            ]),
                        Section::make('Crew war')
                            ->description('Ninja Sage\'s crews on the Crew building: castles in Phase 1 and Phase 2, a token pool for the best crews at the season\'s end. Tokens spent on the war go into the pool by its share.')
                            ->columns(4)->schema([
                                Forms\Components\Toggle::make(self::field('crew.enabled'))->label('Crew building open')->inline(false)
                                    ->helperText('Off: the building says it is closed.'),
                                Forms\Components\TextInput::make(self::field('crew.min_level'))->label('Level to enter')
                                    ->numeric()->integer()->minValue(1)->maxValue(100)->required(),
                                Forms\Components\TextInput::make(self::field('crew.create_tokens'))->label('Create a crew (tokens)')
                                    ->numeric()->integer()->minValue(0)->maxValue(100000)->required(),
                                Forms\Components\TextInput::make(self::field('crew.rename_tokens'))->label('Rename (crew tokens)')
                                    ->numeric()->integer()->minValue(0)->maxValue(100000)->required(),
                                Forms\Components\TextInput::make(self::field('crew.stamina.refill_tokens'))->label('Stamina refill (tokens)')
                                    ->numeric()->integer()->minValue(1)->maxValue(10000)->required(),
                                Forms\Components\TextInput::make(self::field('crew.stamina.upgrade_tokens'))->label('More max stamina (tokens)')
                                    ->numeric()->integer()->minValue(1)->maxValue(100000)->required(),
                                Forms\Components\TextInput::make(self::field('crew.recover.tokens'))->label('Wall repair (tokens)')
                                    ->numeric()->integer()->minValue(1)->maxValue(10000)->required(),
                                Forms\Components\TextInput::make(self::field('crew.minigame.time_tokens'))->label('Mini game time (tokens)')
                                    ->numeric()->integer()->minValue(1)->maxValue(10000)->required(),
                                Forms\Components\TextInput::make(self::field('crew.minigame.heart_tokens'))->label('Mini game heart (tokens)')
                                    ->numeric()->integer()->minValue(1)->maxValue(10000)->required(),
                                Forms\Components\TextInput::make(self::field('crew.pool.base'))->label('Token pool base')
                                    ->numeric()->integer()->minValue(0)->maxValue(10000000)->required()
                                    ->helperText('Tokens in every season\'s pool.'),
                                Forms\Components\TextInput::make(self::field('crew.pool.share'))->label('Pool share of spending (%)')
                                    ->numeric()->integer()->minValue(0)->maxValue(100)->required(),
                                Forms\Components\TextInput::make(self::field('crew.pool.cap'))->label('Pool cap')
                                    ->numeric()->integer()->minValue(0)->maxValue(100000000)->required(),
                            ]),
                        Section::make('Free Ninja Emblem trial')
                            ->description('Every account can take the Ninja Emblem free once, from the game\'s trial popup at start. It gives the Emblem\'s game benefits; its daily tokens and the one-time Secret Scroll stay for the bought Emblem. When it ends nothing is deleted: extra ninjas wait locked until the Emblem is bought, and the player gets a mail.')
                            ->columns(2)->schema([
                                Forms\Components\Toggle::make(self::field('emblem_trial.enabled'))->label('Offer the free trial')->inline(false)
                                    ->helperText('Off: no new trials; running ones go on to their end.'),
                                Forms\Components\TextInput::make(self::field('emblem_trial.days'))->label('Days')
                                    ->numeric()->integer()->minValue(1)->maxValue(30)->required(),
                            ]),
                        Section::make('Welcome gift')
                            ->description('Tokens every new account gets once, with the free Emblem trial (or at its first game login when no trial is offered). They are normal Tokens and never end. Side accounts get nothing: one gift per device and a few per sign-up address.')
                            ->columns(2)->schema([
                                Forms\Components\Toggle::make(self::field('free_tokens.welcome_enabled'))->label('Welcome gift on')->inline(false)
                                    ->helperText('Once per account.'),
                                Forms\Components\TextInput::make(self::field('free_tokens.welcome_amount'))->label('Welcome Tokens')
                                    ->numeric()->integer()->minValue(1)->maxValue(100000)->required(),
                                Forms\Components\Toggle::make(self::field('free_tokens.welcome_one_per_device'))->label('One welcome gift per device')->inline(false)
                                    ->helperText('Another account from the same browser gets none.'),
                                Forms\Components\TextInput::make(self::field('free_tokens.welcome_per_ip'))->label('Welcome gifts per sign-up address')
                                    ->numeric()->integer()->minValue(0)->maxValue(1000)->required()
                                    ->helperText('0 = no limit.'),
                            ]),
                        Section::make('Invite friends')
                            ->description('When a player who registered with an invite link gets a character to this level, the inviter and the friend both get the Tokens after a fair-play check (Invite rewards in the menu). The same device or a failed battle check gets nothing. The same sign-up network, cheat signals or too many rewards in a month wait for staff.')
                            ->columns(2)->schema([
                                Forms\Components\TextInput::make(self::field('referral.required_level'))->label('Required level')
                                    ->numeric()->integer()->minValue(1)->maxValue(100)->required(),
                                Forms\Components\TextInput::make(self::field('referral.reward_tokens'))->label('Tokens for each of the two')
                                    ->numeric()->integer()->minValue(0)->maxValue(100000)->required()
                                    ->helperText('The inviter and the friend each get this. 0 = no Tokens (the Friendship Kunai stays).'),
                                Forms\Components\TextInput::make(self::field('referral.hold_hours'))->label('Check after (hours)')
                                    ->numeric()->integer()->minValue(0)->maxValue(720)->required()
                                    ->helperText('Time between reaching the level and the check, so cheating found meanwhile counts.'),
                                Forms\Components\TextInput::make(self::field('referral.monthly_auto_limit'))->label('Paid by itself per inviter a month')
                                    ->numeric()->integer()->minValue(0)->maxValue(1000)->required()
                                    ->helperText('More in one calendar month wait for staff. 0 = no limit.'),
                                Forms\Components\TextInput::make(self::field('referral.commission_percent'))->label('Share of their purchases (%)')
                                    ->numeric()->integer()->minValue(0)->maxValue(20)->required()
                                    ->helperText('The inviter gets this percent of the tokens the invited player buys in the Store. 0 = off. Not for accounts of the same network or browser.'),
                            ]),
                        Section::make('Activity feed')
                            ->description('Level-ups, PvP wins, new jutsu and other events appear on the website Activity page. Other players can claim a small reward from each post.')
                            ->columns(3)->schema([
                                Forms\Components\Toggle::make(self::field('activity.enabled'))->label('Activity feed on')->inline(false),
                                Forms\Components\TextInput::make(self::field('activity.claim_reward'))->label('Reward per claim')
                                    ->maxLength(60)->regex('/^[A-Za-z0-9_%]+(:\d{1,5})?$/')
                                    ->helperText('e.g. gold_1000 (default) or xp_percent_1.'),
                                Forms\Components\TextInput::make(self::field('activity.daily_claims'))->label('Claims per player per day')
                                    ->numeric()->integer()->minValue(0)->maxValue(100),
                            ]),
                    ]),
                ]),
            ]);
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('save')
                ->label('Save settings')
                ->icon(Heroicon::OutlinedCheckCircle)
                ->action('save'),
            Action::make('testNowPayments')
                ->label('Test NOWPayments')
                ->icon(Heroicon::OutlinedSignal)
                ->color('gray')
                ->action(function (): void {
                    $result = \App\Payments\NowPayments::checkConnection();
                    Notification::make()
                        ->title($result['ok'] ? 'NOWPayments connection OK' : 'NOWPayments problem')
                        ->body($result['message'])
                        ->{$result['ok'] ? 'success' : 'danger'}()
                        ->persistent()
                        ->send();
                }),
            Action::make('discordCommands')
                ->label('Set up Discord commands')
                ->icon(Heroicon::OutlinedCommandLine)
                ->color('gray')
                ->visible(fn () => \App\Social\Discord::botReady())
                ->action(function (): void {
                    try {
                        $n = \App\Social\Discord::registerCommands();
                        Notification::make()->title("$n slash command(s) set up on the Discord server")
                            ->body('Interactions Endpoint URL for the application: ' . route('discord.interactions'))->success()->persistent()->send();
                    } catch (\Throwable $e) {
                        Notification::make()->title('Discord problem')->body(mb_substr($e->getMessage(), 0, 300))->danger()->persistent()->send();
                    }
                }),
            Action::make('testMail')
                ->label('Send test email')
                ->icon(Heroicon::OutlinedPaperAirplane)
                ->color('gray')
                ->requiresConfirmation()
                ->modalDescription(fn () => 'A test message will be sent to ' . auth()->user()->email . ' with the saved mail settings (the first provider that works). Settings, Mail tests each provider.')
                ->action('sendTestMail'),
        ];
    }

    public function save(): void
    {
        $state = $this->form->getState();
        $values = [];

        foreach (Settings::DEFINITIONS as $key => $def) {
            $value = $state[self::field($key)] ?? null;
            if (Settings::isSecret($key) && ($value === null || $value === '')) {
                continue; // empty secret field = keep the saved value
            }
            if (is_array($value) && preg_match('/^downloads\.\w+\.file$/', $key)) {
                $value = (string) (array_values($value)[0] ?? '');   // a single uploaded file
            }
            $values[$key] = is_string($value) ? trim($value) : $value;
        }
        // App shells: an uploaded file's SHA-256 and size are measured (a link keeps what was typed)
        foreach (array_keys(ClientReleases::PLATFORMS) as $p) {
            if (filled($values["downloads.$p.file"] ?? null)) {
                $fp = ClientReleases::fingerprint((string) $values["downloads.$p.file"]);
                $values["downloads.$p.sha256"] = $fp['sha256'];
                $values["downloads.$p.size"] = $fp['size'];
            } elseif (blank($values["downloads.$p.url"] ?? null)) {
                $values["downloads.$p.sha256"] = '';
                $values["downloads.$p.size"] = 0;
            }
        }

        $changed = Settings::save($values, auth()->id());
        Settings::applyToConfig();
        $this->mount();

        Notification::make()
            ->title($changed ? 'Settings saved' : 'Nothing changed')
            ->body($changed ? count($changed) . ' setting(s) updated.' : null)
            ->success()
            ->send();
    }

    public function sendTestMail(): void
    {
        $user = auth()->user();

        try {
            Mail::to($user->email)->send(new AccountActionMail(
                'Genjutsu test email',
                $user->username,
                'This is a test message from the Genjutsu admin panel. If you can read it, outgoing mail works.',
                'Open the website',
                url('/'),
                'Sent ' . now()->toDayDateTimeString() . '.',
            ));
            Notification::make()->title('Test email sent to ' . $user->email)->success()->send();
        } catch (\Throwable $e) {
            Notification::make()->title('Sending failed')->body(mb_substr($e->getMessage(), 0, 300))->danger()->persistent()->send();
        }
    }
}
