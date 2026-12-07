package com.yapetracker.notif;

import android.app.Activity;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Bundle;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;

/**
 * Recibe imagenes de "Compartir -> Yape Tracker" (WhatsApp, galeria...).
 * Copia cada imagen a files/shared/ y deja su ruta en cola en SharedPreferences
 * ("flutter.yape_share_<hora>_<n>"). Luego abre la app, que las lee y las procesa.
 */
public class ShareReceiverActivity extends Activity {
    @Override
    @SuppressWarnings("deprecation")
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        try {
            handle(getIntent());
        } catch (Exception ignored) {
        }
        Intent launch = getPackageManager().getLaunchIntentForPackage(getPackageName());
        if (launch != null) {
            launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            startActivity(launch);
        }
        finish();
    }

    @SuppressWarnings("deprecation")
    private void handle(Intent intent) {
        if (intent == null) return;
        String action = intent.getAction();
        ArrayList<Uri> uris = new ArrayList<>();
        if (Intent.ACTION_SEND.equals(action)) {
            Uri u = (Uri) intent.getParcelableExtra(Intent.EXTRA_STREAM);
            if (u != null) uris.add(u);
        } else if (Intent.ACTION_SEND_MULTIPLE.equals(action)) {
            ArrayList<Uri> list = intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM);
            if (list != null) uris.addAll(list);
        }
        if (uris.isEmpty()) return;

        File dir = new File(getFilesDir(), "shared");
        dir.mkdirs();
        SharedPreferences.Editor ed =
                getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE).edit();
        long now = System.currentTimeMillis();
        int i = 0;
        for (Uri u : uris) {
            try {
                File out = new File(dir, "share_" + now + "_" + i + ".jpg");
                InputStream in = getContentResolver().openInputStream(u);
                if (in == null) continue;
                OutputStream os = new FileOutputStream(out);
                byte[] buf = new byte[8192];
                int n;
                while ((n = in.read(buf)) > 0) os.write(buf, 0, n);
                os.close();
                in.close();
                ed.putString("flutter.yape_share_" + now + "_" + i, out.getAbsolutePath());
                i++;
            } catch (Exception ignored) {
            }
        }
        ed.apply();
    }
}
