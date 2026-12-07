<?php

namespace App\Filament\Resources\ResellerReports;

use App\Filament\Concerns\StaffResource;
use App\Models\ResellerAudit;
use App\Models\ResellerReport;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\HtmlString;

/** Buyers' reports about resellers, with their evidence. */
class ResellerReportResource extends Resource
{
    use StaffResource;

    protected static ?string $model = ResellerReport::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedFlag;

    protected static string|\UnitEnum|null $navigationGroup = 'Resellers';

    protected static ?string $navigationLabel = 'Reports';

    protected static ?int $navigationSort = 3;

    /** Reports on requests of the retired request chat (2026-11-22); kept for the record. */
    protected static bool $shouldRegisterNavigation = false;

    public static function canCreate(): bool
    {
        return false;
    }

    public static function canEdit(\Illuminate\Database\Eloquent\Model $record): bool
    {
        return false;
    }

    public static function getNavigationBadge(): ?string
    {
        $n = ResellerReport::where('status', 'open')->count();

        return $n ? (string) $n : null;
    }

    public static function getNavigationBadgeColor(): ?string
    {
        return 'danger';
    }

    private static function handle(ResellerReport $report, string $status, string $note): void
    {
        $report->forceFill(['status' => $status, 'staff_note' => $note, 'handled_by' => auth()->id(), 'handled_at' => now()])->save();
        ResellerAudit::log('report_' . $status, ['reseller_id' => $report->reseller_id, 'request_id' => $report->request_id], ['report' => $report->id]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('created_at', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['reseller:id,display_name', 'reporter:id,username', 'request:id,public_id']))
            ->columns([
                Tables\Columns\TextColumn::make('created_at')->label('Sent')->dateTime('d M Y H:i')->sortable(),
                Tables\Columns\TextColumn::make('reseller.display_name')->label('Reseller'),
                Tables\Columns\TextColumn::make('reporter.username')->label('From'),
                Tables\Columns\TextColumn::make('reason')->formatStateUsing(fn (string $state) => ResellerReport::REASONS[$state] ?? $state),
                Tables\Columns\TextColumn::make('request.public_id')->label('Request')->placeholder('-'),
                Tables\Columns\TextColumn::make('status')->badge()->color(fn (string $state) => $state === 'open' ? 'danger' : 'gray'),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('status')->options(['open' => 'Open', 'resolved' => 'Resolved', 'dismissed' => 'Dismissed'])->default('open'),
            ])
            ->recordActions([
                Action::make('read')->label('Read')->icon(Heroicon::OutlinedEye)->color('gray')
                    ->modalHeading('Report')
                    ->modalContent(fn (ResellerReport $r) => new HtmlString('<div style="font-size:14px;display:grid;gap:8px"><p style="white-space:pre-wrap">' . e($r->body) . '</p>'
                        . ($r->evidence ? '<p><b>Evidence:</b> ' . e($r->evidence) . '</p>' : '')
                        . ($r->staff_note ? '<p><b>Staff note:</b> ' . e($r->staff_note) . '</p>' : '') . '</div>'))
                    ->modalSubmitAction(false)->modalCancelActionLabel('Close'),
                Action::make('resolve')->label('Resolved')->icon(Heroicon::OutlinedCheckCircle)->color('success')
                    ->visible(fn (ResellerReport $r) => $r->status === 'open')
                    ->form([Forms\Components\TextInput::make('note')->label('What was done')->required()->maxLength(500)])
                    ->action(function (ResellerReport $record, array $data): void {
                        self::handle($record, 'resolved', $data['note']);
                        Notification::make()->title('Report closed')->success()->send();
                    }),
                Action::make('dismiss')->label('Dismiss')->icon(Heroicon::OutlinedXMark)->color('gray')
                    ->visible(fn (ResellerReport $r) => $r->status === 'open')
                    ->form([Forms\Components\TextInput::make('note')->label('Why')->required()->maxLength(500)])
                    ->action(function (ResellerReport $record, array $data): void {
                        self::handle($record, 'dismissed', $data['note']);
                        Notification::make()->title('Report dismissed')->success()->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListResellerReports::route('/')];
    }
}
