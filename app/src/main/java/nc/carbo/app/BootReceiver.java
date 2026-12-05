package nc.carbo.app;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** Android efface les alarmes au redémarrage : on les reprogramme. */
public class BootReceiver extends BroadcastReceiver {

    @Override
    public void onReceive(Context c, Intent i) {
        String a = i.getAction();
        if (Intent.ACTION_BOOT_COMPLETED.equals(a)
                || Intent.ACTION_MY_PACKAGE_REPLACED.equals(a)
                || "android.app.action.SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED".equals(a)) {
            Alarms.rearmAll(c);
        }
    }
}
