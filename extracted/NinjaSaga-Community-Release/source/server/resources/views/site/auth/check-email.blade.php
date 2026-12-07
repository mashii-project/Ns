@extends('site.layout')

@section('title', 'Check Your Email')

@section('content')
<section class="form center" style="max-width:720px">
    <h1 class="box-title" style="color:var(--accent)">Check Your Email</h1>
    <div style="height:22px"></div>
    @if (session('status'))<div class="alert alert-ok" role="status">{{ session('status') }}</div>@endif

    <p style="color:var(--ink-2)">We sent a verification link to <b style="color:var(--ink)">{{ $email }}</b>.<br>Please check your inbox and click the link to activate your account.</p>
    <p class="muted" style="font-size:14px;margin:18px 0 22px">Didn't receive it? Check your spam folder, or resend below.</p>

    <form method="POST" action="{{ route('site.verify.resend') }}">
        @csrf
        <button class="cta" type="submit" style="width:100%;font-size:17px">Resend Verification Email</button>
    </form>

    <div class="form-links"><a href="{{ route('site.login') }}">&larr; Back to Login</a></div>
</section>
@endsection
