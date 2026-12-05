package nc.carbo.app;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** Reçoit l'alarme à l'heure dite et affiche la notification. */
public class AlarmReceiver extends BroadcastReceiver {

    @Override
    public void onReceive(Context c, Intent i) {
        String id = i.getStringExtra("id");
        if (id == null) {
            return;
        }
        String title = i.getStringExtra("title");
        String text = i.getStringExtra("text");
        Alarms.show(c, id, title != null ? title : "Carbo", text != null ? text : "");
        c.getSharedPreferences(Alarms.PREFS, Context.MODE_PRIVATE).edit().remove(id).apply();
    }
}
