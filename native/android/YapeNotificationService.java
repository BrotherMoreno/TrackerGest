package com.yapetracker.notif;

import android.app.Notification;
import android.content.ComponentName;
import android.content.SharedPreferences;
import android.os.Build;
import android.os.Bundle;
import android.service.notification.NotificationListenerService;
import android.service.notification.StatusBarNotification;

import org.json.JSONObject;

/**
 * Lee SOLO las notificaciones de la app Yape y las deja en cola dentro de
 * SharedPreferences ("FlutterSharedPreferences"), con claves "yape_n_<hora>_<id>".
 * La app Flutter las lee con shared_preferences cuando se abre (o cada 10 s si ya esta abierta).
 * Nada sale del telefono.
 */
public class YapeNotificationService extends NotificationListenerService {
    private static final String YAPE_PKG = "com.bcp.innovacxion.yapeapp";
    private static final String PREFS = "FlutterSharedPreferences";
    private static final String KEY_CONNECTED = "flutter.yape_listener_connected_at";

    private SharedPreferences prefs() {
        return getApplicationContext().getSharedPreferences(PREFS, MODE_PRIVATE);
    }

    @Override
    public void onListenerConnected() {
        prefs().edit().putString(KEY_CONNECTED, String.valueOf(System.currentTimeMillis())).apply();
    }

    @Override
    public void onListenerDisconnected() {
        if (Build.VERSION.SDK_INT >= 24) {
            try {
                NotificationListenerService.requestRebind(
                        new ComponentName(this, YapeNotificationService.class));
            } catch (Exception ignored) {
            }
        }
    }

    @Override
    public void onNotificationPosted(StatusBarNotification sbn) {
        try {
            if (sbn == null || !YAPE_PKG.equals(sbn.getPackageName())) return;
            Notification n = sbn.getNotification();
            if (n == null || n.extras == null) return;
            Bundle e = n.extras;
            CharSequence title = e.getCharSequence(Notification.EXTRA_TITLE);
            CharSequence text = e.getCharSequence(Notification.EXTRA_BIG_TEXT);
            if (text == null) text = e.getCharSequence(Notification.EXTRA_TEXT);

            JSONObject o = new JSONObject();
            o.put("title", title == null ? "" : title.toString());
            o.put("text", text == null ? "" : text.toString());
            o.put("time", sbn.getPostTime());

            String key = "flutter.yape_n_" + sbn.getPostTime() + "_" + sbn.getId();
            prefs().edit().putString(key, o.toString()).apply();
        } catch (Exception ignored) {
        }
    }
}
