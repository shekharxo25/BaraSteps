package com.barasteps.bara_health

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Bundle
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/**
 * Privacy rationale Health Connect requires. Shown from the Health Connect
 * app (Android 9–13) and the system permission-usage screen (Android 14+,
 * via the `ViewPermissionUsageActivity` alias).
 *
 * Copy comes from the `bara_health_rationale_*` strings (the app can override
 * them). A privacy-policy button appears when the app's manifest sets
 * `<meta-data android:name="com.barasteps.bara_health.PRIVACY_POLICY_URL" .../>`.
 */
class PermissionsRationaleActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val pad = (24 * resources.displayMetrics.density).toInt()
        val column = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(pad, pad, pad, pad)
        }
        column.addView(TextView(this).apply {
            setText(R.string.bara_health_rationale_title)
            textSize = 22f
            setPadding(0, 0, 0, pad / 2)
        })
        column.addView(TextView(this).apply {
            setText(R.string.bara_health_rationale_text)
            textSize = 16f
        })
        privacyPolicyUrl()?.let { url ->
            column.addView(Button(this).apply {
                setText(R.string.bara_health_privacy_policy)
                setOnClickListener { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) }
            })
        }
        setContentView(ScrollView(this).apply {
            addView(column, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT))
        })
    }

    private fun privacyPolicyUrl(): String? = try {
        packageManager.getApplicationInfo(packageName, PackageManager.GET_META_DATA)
            .metaData?.getString(META_PRIVACY_URL)
    } catch (e: PackageManager.NameNotFoundException) {
        null
    }

    companion object {
        const val META_PRIVACY_URL = "com.barasteps.bara_health.PRIVACY_POLICY_URL"
    }
}
