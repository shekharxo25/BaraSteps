package com.barasteps.barasteps.widget

import android.content.Context
import android.content.Intent
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.updateAll
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/**
 * Hosts [BaraWidget]. Besides the usual APPWIDGET_UPDATE (placement and
 * `updatePeriodMillis`, which moves Bara and the light through the day), it
 * redraws on:
 *  - [ACTION_SNAPSHOT_UPDATED]: bara_health's WorkManager job and live-walk
 *    service changed the snapshot meaningfully (package-scoped broadcast);
 *  - time, zone and date changes, so a new day shows 0 steps and the streak
 *    as it stood before today.
 * The app can also call `HomeWidget.updateWidget(qualifiedAndroidName:
 * 'com.barasteps.barasteps.widget.BaraWidgetReceiver')` after writing.
 */
class BaraWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = BaraWidget()

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_SNAPSHOT_UPDATED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_DATE_CHANGED,
            Intent.ACTION_LOCALE_CHANGED,
            -> {
                val pending = goAsync()
                scope.launch {
                    try {
                        glanceAppWidget.updateAll(context)
                    } finally {
                        pending.finish()
                    }
                }
            }
        }
    }

    companion object {
        /** Sent by bara_health (`SnapshotStore.ACTION_SNAPSHOT_UPDATED`). */
        const val ACTION_SNAPSHOT_UPDATED = "com.barasteps.bara_health.ACTION_SNAPSHOT_UPDATED"
        private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    }
}
