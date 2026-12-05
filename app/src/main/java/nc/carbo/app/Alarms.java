package nc.carbo.app;

import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.media.AudioAttributes;
import android.media.RingtoneManager;
import android.net.Uri;
import android.os.Build;

import org.json.JSONException;
import org.json.JSONObject;

import java.util.Map;

/** Programmation des alarmes (AlarmManager) et affichage de la notification. */
final class Alarms {

    static final String CHANNEL = "carbo_alarme";
    static final String PREFS = "alarmes";

    private Alarms() {
    }

    static void createChannel(Context c) {
        NotificationManager nm = c.getSystemService(NotificationManager.class);
        if (nm == null || nm.getNotificationChannel(CHANNEL) != null) {
            return;
        }
        NotificationChannel ch = new NotificationChannel(CHANNEL, "Fin de carbonatation",
                NotificationManager.IMPORTANCE_HIGH);
        ch.setDescription("Prévient quand il faut redescendre la pression ou quand le fût est prêt");
        ch.enableVibration(true);
        ch.setVibrationPattern(new long[]{0, 700, 300, 700, 300, 1000});
        AudioAttributes aa = new AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build();
        ch.setSound(RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM), aa);
        nm.createNotificationChannel(ch);
    }

    /** Enregistre l'alarme (pour la reprogrammer après un redémarrage) puis l'arme. */
    static boolean schedule(Context c, String id, long at, String title, String text) {
        try {
            JSONObject o = new JSONObject();
            o.put("at", at);
            o.put("title", title);
            o.put("text", text);
            prefs(c).edit().putString(id, o.toString()).apply();
        } catch (JSONException e) {
            return false;
        }
        return arm(c, id, at, title, text);
    }

    static boolean arm(Context c, String id, long at, String title, String text) {
        AlarmManager am = c.getSystemService(AlarmManager.class);
        if (am == null) {
            return false;
        }
        PendingIntent fire = firePending(c, id, title, text);
        boolean exact = Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms();
        if (exact) {
            Intent open = new Intent(c, MainActivity.class);
            PendingIntent show = PendingIntent.getActivity(c, 0, open,
                    PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
            am.setAlarmClock(new AlarmManager.AlarmClockInfo(at, show), fire);
        } else {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, fire);
        }
        return exact;
    }

    static void cancel(Context c, String id) {
        prefs(c).edit().remove(id).apply();
        AlarmManager am = c.getSystemService(AlarmManager.class);
        if (am != null) {
            am.cancel(firePending(c, id, "", ""));
        }
        NotificationManager nm = c.getSystemService(NotificationManager.class);
        if (nm != null) {
            nm.cancel(id.hashCode());
        }
    }

    /** Après un redémarrage ou une mise à jour : réarme tout, et prévient tout de suite pour ce qui a été manqué. */
    static void rearmAll(Context c) {
        SharedPreferences p = prefs(c);
        long now = System.currentTimeMillis();
        for (Map.Entry<String, ?> e : p.getAll().entrySet()) {
            try {
                JSONObject o = new JSONObject(String.valueOf(e.getValue()));
                long at = o.getLong("at");
                String title = o.optString("title", "Carbo");
                String text = o.optString("text", "");
                if (at <= now) {
                    show(c, e.getKey(), title, text);
                    p.edit().remove(e.getKey()).apply();
                } else {
                    arm(c, e.getKey(), at, title, text);
                }
            } catch (JSONException ignored) {
                p.edit().remove(e.getKey()).apply();
            }
        }
    }

    static void show(Context c, String id, String title, String text) {
        createChannel(c);
        Intent open = new Intent(c, MainActivity.class)
                .setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        PendingIntent tap = PendingIntent.getActivity(c, 1, open,
                PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
        Notification n = new Notification.Builder(c, CHANNEL)
                .setSmallIcon(R.drawable.ic_stat)
                .setContentTitle(title)
                .setContentText(text)
                .setStyle(new Notification.BigTextStyle().bigText(text))
                .setCategory(Notification.CATEGORY_ALARM)
                .setAutoCancel(true)
                .setContentIntent(tap)
                .build();
        NotificationManager nm = c.getSystemService(NotificationManager.class);
        if (nm != null) {
            nm.notify(id.hashCode(), n);
        }
    }

    private static PendingIntent firePending(Context c, String id, String title, String text) {
        Intent i = new Intent(c, AlarmReceiver.class)
                .setAction("nc.carbo.app.ALARME")
                .setData(Uri.parse("carbo://alarme/" + Uri.encode(id)))
                .putExtra("id", id)
                .putExtra("title", title)
                .putExtra("text", text);
        return PendingIntent.getBroadcast(c, 0, i,
                PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
    }

    private static SharedPreferences prefs(Context c) {
        return c.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }
}
