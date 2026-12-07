package cc.genjutsu.app;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Intent;
import android.net.Uri;
import android.util.Base64;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.security.KeyFactory;
import java.security.PublicKey;
import java.security.Signature;
import java.security.spec.X509EncodedKeySpec;
import org.json.JSONObject;

/**
 * At start: asks the website which app version is current (GET /api/client/version, signed with
 * the release key whose public half this app carries). Below the minimum version the app must
 * update before it plays; below the latest an update is offered. A missing or unsigned answer
 * changes nothing (the website itself also sends outdated apps to the update page).
 */
final class UpdateCheck extends Thread {
    private final Activity activity;

    UpdateCheck(Activity activity) {
        this.activity = activity;
        setDaemon(true);
    }

    @Override
    public void run() {
        try {
            HttpURLConnection c = (HttpURLConnection) new URL(Config.BASE + "/api/client/version?platform=android").openConnection();
            c.setConnectTimeout(8000);
            c.setReadTimeout(8000);
            c.setRequestProperty("Accept", "application/json");
            c.setRequestProperty("User-Agent", "GenjutsuShell/android/" + Config.VERSION);
            if (c.getResponseCode() != 200) {
                return;
            }
            JSONObject j = new JSONObject(read(c.getInputStream()));
            String payload = j.getString("platform") + "\n" + j.getString("version") + "\n" + j.getString("min_version")
                    + "\n" + j.getString("url") + "\n" + j.getString("sha256");
            if (!"android".equals(j.getString("platform")) || !verify(payload, j.getString("signature"))) {
                return;
            }
            final String latest = j.getString("version");
            final String url = j.getString("url");
            final boolean must = compare(Config.VERSION, j.getString("min_version")) < 0;
            if (!must && compare(Config.VERSION, latest) >= 0) {
                return;
            }
            activity.runOnUiThread(() -> show(must, latest, url));
        } catch (Exception ignored) {
            // no answer: play on
        }
    }

    static boolean verify(String data, String signature) throws Exception {
        PublicKey key = KeyFactory.getInstance("RSA").generatePublic(new X509EncodedKeySpec(Base64.decode(Config.PUBLIC_KEY, Base64.DEFAULT)));
        Signature s = Signature.getInstance("SHA256withRSA");
        s.initVerify(key);
        s.update(data.getBytes(StandardCharsets.UTF_8));
        return s.verify(Base64.decode(signature, Base64.DEFAULT));
    }

    /** "1.2.10" against "1.2.9": numbers, not text. */
    static int compare(String a, String b) {
        String[] x = a.split("\\.");
        String[] y = b.split("\\.");
        for (int i = 0; i < Math.max(x.length, y.length); i++) {
            int p = i < x.length ? Integer.parseInt(x[i]) : 0;
            int q = i < y.length ? Integer.parseInt(y[i]) : 0;
            if (p != q) {
                return p < q ? -1 : 1;
            }
        }
        return 0;
    }

    private static String read(InputStream in) throws Exception {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        while ((n = in.read(buf)) > 0) {
            out.write(buf, 0, n);
        }
        in.close();
        return out.toString("UTF-8");
    }

    private void show(boolean must, String latest, String url) {
        if (activity.isFinishing()) {
            return;
        }
        AlertDialog.Builder b = new AlertDialog.Builder(activity)
                .setTitle(must ? "Update needed" : "Update available")
                .setMessage(must
                        ? "This Genjutsu app is too old to play. Install version " + latest + ": your account and ninjas stay as they are."
                        : "Genjutsu " + latest + " is ready. Your account and ninjas stay as they are.")
                .setPositiveButton("Download", (d, w) -> {
                    activity.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url)));
                    if (must) {
                        activity.finish();
                    }
                });
        if (must) {
            b.setCancelable(false);
        } else {
            b.setNegativeButton("Later", null);
        }
        b.show();
    }
}
