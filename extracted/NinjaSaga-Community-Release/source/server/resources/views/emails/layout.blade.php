<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="color-scheme" content="dark light">
    <title>{{ $subjectLine ?? 'Genjutsu' }}</title>
</head>
<body style="margin:0;padding:0;background:#0d0814;font-family:'Segoe UI',Arial,sans-serif;color:#e9e1f3;">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#0d0814;padding:28px 12px;">
    <tr>
        <td align="center">
            <table role="presentation" width="520" cellpadding="0" cellspacing="0" style="max-width:520px;width:100%;background:#1a0f26;border:1px solid #3a2452;border-radius:10px;overflow:hidden;">
                <tr>
                    <td align="center" style="background:linear-gradient(180deg,#6b2bb3,#43166f);background-color:#56209a;padding:26px 20px;">
                        <span style="font-size:24px;font-weight:800;letter-spacing:2px;color:#ffffff;">&#9775;&nbsp; GENJUTSU</span>
                    </td>
                </tr>
                <tr>
                    <td style="padding:32px 34px 10px;font-size:15px;line-height:1.65;color:#d9cdea;">
                        @yield('body')
                    </td>
                </tr>
                <tr>
                    <td style="padding:20px 34px 26px;font-size:12px;line-height:1.6;color:#8f7ea8;border-top:1px solid #2c1a3f;" align="center">
                        &copy; {{ now()->year }} Genjutsu. All Rights Reserved.<br>
                        @hasSection('footer')
                            @yield('footer')
                        @else
                            You are receiving this because this address was used on {{ config('genjutsu.domain') }}.
                        @endif
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
</body>
</html>
