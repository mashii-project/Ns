@extends('emails.layout')

@section('body')
    <p style="margin:0 0 20px;">Hi <b style="color:#ffffff;">{{ $username }}</b>, {{ count($posts) > 1 ? 'here is what is new on Genjutsu.' : 'there is news on Genjutsu.' }}</p>
    @foreach($posts as $post)
        <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="margin:0 0 22px;background:#140b1e;border:1px solid #2c1a3f;border-radius:8px;overflow:hidden;">
            <tr>
                <td>
                    <a href="{{ $post['url'] }}"><img src="{{ $post['image'] }}" alt="" width="452" style="display:block;width:100%;max-width:452px;height:auto;border:0;"></a>
                </td>
            </tr>
            <tr>
                <td style="padding:16px 18px 18px;">
                    <a href="{{ $post['url'] }}" style="font-size:17px;font-weight:700;color:#ffffff;text-decoration:none;">{{ $post['title'] }}</a>
                    @if($post['excerpt'] !== '')
                        <p style="margin:8px 0 14px;font-size:14px;line-height:1.6;color:#cbbde0;">{{ $post['excerpt'] }}</p>
                    @endif
                    <a href="{{ $post['url'] }}" style="display:inline-block;padding:9px 20px;font-size:13px;font-weight:700;color:#ffffff;text-decoration:none;border-radius:6px;background-color:#8f2fd6;">Read more</a>
                </td>
            </tr>
        </table>
    @endforeach
    @if($more > 0)
        <p style="margin:0 0 22px;text-align:center;"><a href="{{ $newsUrl }}" style="color:#c27bff;">{{ $more }} more {{ $more === 1 ? 'post' : 'posts' }} on the news page</a></p>
    @endif
@endsection

@section('footer')
    You get news e-mails because you turned them on for {{ $username }} on {{ config('genjutsu.domain') }}.<br>
    <a href="{{ $unsubscribeUrl }}" style="color:#c27bff;">Unsubscribe</a> &nbsp;&middot;&nbsp; <a href="{{ $settingsUrl }}" style="color:#c27bff;">E-mail settings</a>
@endsection
