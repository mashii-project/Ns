package cc.genjutsu.app;

/** The page shown when the website cannot be reached (no connection). */
final class Offline {
    private Offline() {
    }

    static String page() {
        return "<!doctype html><html><head><meta name=viewport content='width=device-width,initial-scale=1'>"
                + "<style>html,body{height:100%;margin:0;background:#0d0716;color:#e8dcf5;font:16px sans-serif}"
                + "body{display:grid;place-content:center;text-align:center;gap:14px;padding:20px}"
                + "a{display:inline-block;padding:12px 26px;border-radius:6px;background:#8f2fd6;color:#fff;text-decoration:none;font-weight:700}</style>"
                + "</head><body><h2 style='margin:0'>No connection</h2><p style='margin:0'>Genjutsu needs the internet. Check it, then try again.</p>"
                + "<p><a href='" + Config.BASE + "/play'>Try again</a></p></body></html>";
    }
}
