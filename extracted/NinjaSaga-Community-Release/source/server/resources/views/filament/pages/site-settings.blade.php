<x-filament-panels::page>
    {{-- A save button under the fields too (the header one is easy to miss); Enter saves as well. --}}
    <form wire:submit="save">
        {{ $this->form }}

        <div style="margin-top: 1.25rem">
            <x-filament::button type="submit" icon="heroicon-o-check-circle">Save settings</x-filament::button>
        </div>
    </form>
</x-filament-panels::page>
