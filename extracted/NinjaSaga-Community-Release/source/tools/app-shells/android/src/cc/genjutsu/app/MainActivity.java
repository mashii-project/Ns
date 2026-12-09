package cc.genjutsu.app;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.WindowManager;
import android.webkit.CookieManager;
import android.webkit.RenderProcessGoneDetail;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;

/**
 * NinjaSaga for Android: the live website in a full-screen WebView, landscape, the screen kept on.
 * Only the official site (and Discord's sign-in, for linking an account) opens inside; payment pages
 * and every other link open in the browser.
 * The game files never live in the app, so the site's own protections stay in force.
 * If Android kills the WebView's renderer (memory), the WebView is rebuilt and the game reloads.
 */
public class MainActivity extends Activity {
    private static final String TAG = "NinjaSaga";
    private static final int PICK_FILE = 7;
    private static final int MATCH = ViewGroup.LayoutParams.MATCH_PARENT;

    private FrameLayout root;
    private WebView web;
    private Chrome chrome;   // WebView.getWebChromeClient() needs Android 8
    private View fullView;
    private WebChromeClient.CustomViewCallback fullCallback;
    private ValueCallback<Uri[]> fileCallback;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        if (Build.VERSION.SDK_INT >= 28) {
            WindowManager.LayoutParams lp = getWindow().getAttributes();
            lp.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
            getWindow().setAttributes(lp);
        }
        root = new FrameLayout(this);
        root.setBackgroundColor(Color.BLACK);
        setContentView(root);
        immersive();

        // the website knows the app and its version (outdated apps get the update page); the cookie
        // too, because the pages the site's service worker fetches carry the phone's own User-Agent
        CookieManager cookies = CookieManager.getInstance();
        cookies.setAcceptCookie(true);
        cookies.setCookie(Config.BASE, "gj_shell=android/" + Config.VERSION + "; Path=/; Max-Age=31536000; SameSite=Lax"
                + (Config.BASE.startsWith("https:") ? "; Secure" : ""));
        cookies.flush();

        setupWeb();
        if (state == null || web.restoreState(state) == null) {
            web.loadUrl(Config.BASE + "/play");
        }
        new UpdateCheck(this).start();
    }

    /** A new WebView with the app's settings (also used to recover from a dead renderer). */
    private void setupWeb() {
        web = new WebView(this);
        web.setBackgroundColor(Color.BLACK);
        root.addView(web, 0, new FrameLayout.LayoutParams(MATCH, MATCH));

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setUseWideViewPort(true);
        s.setLoadWithOverviewMode(true);
        s.setSupportZoom(false);
        s.setBuiltInZoomControls(false);
        s.setDisplayZoomControls(false);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setCacheMode(WebSettings.LOAD_DEFAULT);
        s.setUserAgentString(s.getUserAgentString() + " GenjutsuShell/android/" + Config.VERSION);

        web.setWebViewClient(new Client());
        chrome = new Chrome();
        web.setWebChromeClient(chrome);
        web.setDownloadListener((url, agent, disposition, mime, length) -> openOutside(url));
    }

    /** Status and navigation bars hidden; a swipe shows them for a moment. */
    private void immersive() {
        if (Build.VERSION.SDK_INT >= 30) {
            getWindow().setDecorFitsSystemWindows(false);
            WindowInsetsController c = getWindow().getInsetsController();
            if (c != null) {
                c.hide(WindowInsets.Type.systemBars());
                c.setSystemBarsBehavior(WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
            }
        } else {
            getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
                    | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                    | View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                    | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN);
        }
    }

    static boolean ours(Uri u) {
        String scheme = u.getScheme();
        String host = u.getHost();
        return scheme != null && host != null && (scheme.equals("https") || scheme.equals("http"))
                && (host.equalsIgnoreCase(Config.HOST) || host.equalsIgnoreCase("www." + Config.HOST));
    }

    /** The website, and Discord's sign-in for linking an account (it comes back to the website). */
    static boolean inside(Uri u) {
        if (ours(u)) {
            return true;
        }
        String path = u.getPath() == null ? "" : u.getPath();
        return "https".equals(u.getScheme()) && "discord.com".equalsIgnoreCase(u.getHost())
                && (path.startsWith("/oauth2/") || path.equals("/login"));
    }

    void openOutside(String url) {
        try {
            startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url)));
        } catch (ActivityNotFoundException ignored) {
            // nothing on the phone opens it
        }
    }

    private final class Client extends WebViewClient {
        @Override
        public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
            if (inside(request.getUrl())) {
                return false;
            }
            openOutside(request.getUrl().toString());
            return true;
        }

        @Override
        public void onReceivedError(WebView view, WebResourceRequest request, WebResourceError error) {
            if (request.isForMainFrame()) {
                view.loadDataWithBaseURL(Config.BASE, Offline.page(), "text/html", "utf-8", null);
            }
        }

        // Android killed or crashed the renderer (usually memory): build a new WebView and reload
        @Override
        public boolean onRenderProcessGone(WebView view, RenderProcessGoneDetail detail) {
            Log.w(TAG, "WebView renderer gone, crashed=" + detail.didCrash());
            if (view != web) {
                return true;
            }
            if (fullView != null) {
                root.removeView(fullView);
                fullView = null;
                fullCallback = null;
            }
            root.removeView(web);
            web.destroy();
            setupWeb();
            web.loadUrl(Config.BASE + "/play");
            return true;
        }
    }

    private final class Chrome extends WebChromeClient {
        // the game's full-screen button (Fullscreen API)
        @Override
        public void onShowCustomView(View view, CustomViewCallback callback) {
            if (fullView != null) {
                callback.onCustomViewHidden();
                return;
            }
            fullView = view;
            fullCallback = callback;
            root.addView(view, new FrameLayout.LayoutParams(MATCH, MATCH));
            immersive();
        }

        @Override
        public void onHideCustomView() {
            if (fullView == null) {
                return;
            }
            root.removeView(fullView);
            fullView = null;
            if (fullCallback != null) {
                fullCallback.onCustomViewHidden();
            }
            fullCallback = null;
            immersive();
        }

        // picture uploads (profile photo)
        @Override
        public boolean onShowFileChooser(WebView view, ValueCallback<Uri[]> callback, FileChooserParams params) {
            if (fileCallback != null) {
                fileCallback.onReceiveValue(null);
            }
            fileCallback = callback;
            try {
                startActivityForResult(params.createIntent(), PICK_FILE);
            } catch (ActivityNotFoundException e) {
                fileCallback = null;
                return false;
            }
            return true;
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode == PICK_FILE && fileCallback != null) {
            fileCallback.onReceiveValue(WebChromeClient.FileChooserParams.parseResult(resultCode, data));
            fileCallback = null;
            return;
        }
        super.onActivityResult(requestCode, resultCode, data);
    }

    @Override
    public void onBackPressed() {
        if (fullView != null) {
            chrome.onHideCustomView();
        } else if (web.canGoBack()) {
            web.goBack();
        } else {
            super.onBackPressed();
        }
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus) {
            immersive();
        }
    }

    @Override
    protected void onPause() {
        super.onPause();
        web.onPause();
        CookieManager.getInstance().flush();
    }

    @Override
    protected void onResume() {
        super.onResume();
        web.onResume();
        immersive();
    }

    @Override
    protected void onSaveInstanceState(Bundle out) {
        super.onSaveInstanceState(out);
        web.saveState(out);
    }

    @Override
    protected void onDestroy() {
        root.removeView(web);
        web.destroy();
        super.onDestroy();
    }
}
