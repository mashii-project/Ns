@extends('emails.layout')

@section('body')
    @if($greeting)
        <p style="margin:0 0 14px;">Hi <b style="color:#ffffff;">{{ $username }}</b>,</p>
    @endif
    <p style="margin:0 0 {{ $points ? 14 : 24 }}px;">{{ $intro }}</p>
    @if($points)
        @if($pointsTitle !== '')
            <p style="margin:0 0 8px;color:#ffffff;font-weight:700;">{{ $pointsTitle }}</p>
        @endif
        <ul style="margin:0 0 24px;padding:0 0 0 20px;">
            @foreach($points as $point)
                <li style="margin:0 0 8px;">{{ $point }}</li>
            @endforeach
        </ul>
    @endif
    @if($buttons)
        <p style="margin:0 0 18px;text-align:center;">
            @foreach($buttons as [$label, $href])
                <a href="{{ $href }}" style="display:inline-block;margin:0 5px 8px;padding:13px 28px;font-size:15px;font-weight:700;color:#ffffff;text-decoration:none;border-radius:6px;background-color:#8f2fd6;">{{ $label }}</a>
            @endforeach
        </p>
    @else
        <table role="presentation" cellpadding="0" cellspacing="0" align="center" style="margin:0 auto 26px;">
            <tr>
                <td style="border-radius:6px;background-color:#8f2fd6;">
                    <a href="{{ $url }}" style="display:inline-block;padding:14px 32px;font-size:15px;font-weight:700;color:#ffffff;text-decoration:none;border-radius:6px;">{{ $button }}</a>
                </td>
            </tr>
        </table>
    @endif
    @if($note !== '')
        <p style="margin:0 0 14px;font-size:13px;color:#a897c0;">{!! $note !!}</p>
    @endif
    @unless($buttons)
        <p style="margin:0 0 22px;font-size:12px;color:#8f7ea8;word-break:break-all;">If the button doesn't work, copy and paste this link into your browser:<br>
            <a href="{{ $url }}" style="color:#c27bff;">{{ $url }}</a></p>
    @endunless
@endsection
