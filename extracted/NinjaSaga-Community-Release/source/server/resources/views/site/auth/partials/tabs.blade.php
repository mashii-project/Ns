<div class="tabs" role="tablist">
    <a href="{{ route('site.login') }}" role="tab" @class(['active' => $active === 'login']) aria-selected="{{ $active === 'login' ? 'true' : 'false' }}">Login</a>
    <a href="{{ route('site.register') }}" role="tab" @class(['active' => $active === 'register']) aria-selected="{{ $active === 'register' ? 'true' : 'false' }}">Register</a>
</div>
@if (session('status'))<div class="alert alert-ok" role="status">{{ session('status') }}</div>@endif
@if (session('error'))<div class="alert alert-err" role="alert">{{ session('error') }}</div>@endif
