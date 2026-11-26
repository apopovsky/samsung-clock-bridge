package com.local.samsungclockbridge;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.provider.AlarmClock;

public class ClockBridgeActivity extends Activity {
    private static final String SAMSUNG_CLOCK_PKG = "com.sec.android.app.clockpackage";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        boolean launched = false;

        // 1. Try opening Samsung Clock directly on the Alarms tab (we hold SET_ALARM)
        try {
            Intent alarmsIntent = new Intent(AlarmClock.ACTION_SHOW_ALARMS);
            alarmsIntent.setPackage(SAMSUNG_CLOCK_PKG);
            alarmsIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(alarmsIntent);
            launched = true;
        } catch (Exception ignored) {
            // Fall back to standard launcher intent below
        }

        // 2. Fallback: open Samsung Clock main activity
        if (!launched) {
            try {
                Intent launchIntent = getPackageManager().getLaunchIntentForPackage(SAMSUNG_CLOCK_PKG);
                if (launchIntent != null) {
                    launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    startActivity(launchIntent);
                }
            } catch (Exception ignored) {
                // Nothing else to do
            }
        }

        finish();
        overridePendingTransition(0, 0);
    }
}
