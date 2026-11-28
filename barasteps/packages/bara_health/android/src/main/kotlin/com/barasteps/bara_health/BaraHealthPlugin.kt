package com.barasteps.bara_health

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.pm.PackageManager
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.ContextCompat
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import java.util.concurrent.atomic.AtomicInteger
import kotlin.coroutines.resume

/**
 * Pigeon host API for Android. The app's MainActivity must be a
 * FlutterFragmentActivity (a ComponentActivity) for the permission UI.
 */
class BaraHealthPlugin : FlutterPlugin, ActivityAware, BaraHealthHostApi {
    private lateinit var context: Context
    private lateinit var reader: HealthReader
    private var events: BaraHealthEventsApi? = null
    private var activity: ComponentActivity? = null
    private var scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val requestCounter = AtomicInteger()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        reader = HealthReader(context)
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
        BaraHealthHostApi.setUp(binding.binaryMessenger, this)
        val api = BaraHealthEventsApi(binding.binaryMessenger)
        events = api
        LiveWalkBus.listener = { sample -> api.onLiveWalkUpdate(sample) {} }
        BackgroundEvents.listener = { event -> api.onBackgroundRefresh(event) {} }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        BaraHealthHostApi.setUp(binding.binaryMessenger, null)
        LiveWalkBus.listener = null
        BackgroundEvents.listener = null
        events = null
        scope.cancel()
    }

    // ActivityAware

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity as? ComponentActivity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    // BaraHealthHostApi

    override fun availability(): AvailabilityResult {
        val status = when (reader.sdkStatus) {
            HealthConnectClient.SDK_AVAILABLE -> HealthAvailability.AVAILABLE
            HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED -> HealthAvailability.NEEDS_INSTALL
            else -> HealthAvailability.NOT_SUPPORTED
        }
        return AvailabilityResult(
            status = status,
            backgroundReadSupported = runCatching { reader.backgroundReadSupported() }.getOrDefault(false),
            pedometerAvailable = reader.stepCounterAvailable,
        )
    }

    override fun requestAuthorization(callback: (Result<AuthorizationResult>) -> Unit) {
        val act = activity ?: return callback(
            Result.failure(
                BaraHealthFlutterError(ErrorCodes.NO_ACTIVITY, "requestAuthorization needs a FlutterFragmentActivity", null),
            ),
        )
        scope.launch {
            try {
                if (reader.isAvailable) {
                    val wanted = reader.wantedPermissions()
                    val missing = wanted - reader.grantedPermissions()
                    if (missing.isNotEmpty()) {
                        launchForResult(act, PermissionController.createRequestPermissionResultContract(), missing)
                    }
                }
                if (!hasActivityRecognition()) {
                    launchForResult(
                        act,
                        ActivityResultContracts.RequestPermission(),
                        Manifest.permission.ACTIVITY_RECOGNITION,
                    )
                }
                callback(Result.success(currentAuthorization()))
            } catch (e: Exception) {
                callback(Result.failure(e))
            }
        }
    }

    override fun authorizationStatus(callback: (Result<AuthorizationResult>) -> Unit) {
        scope.launch { callback(runCatching { currentAuthorization() }) }
    }

    override fun todayTotals(callback: (Result<DayTotals>) -> Unit) {
        scope.launch { callback(runCatching { reader.today(stride()) }) }
    }

    override fun dailyTotals(fromDay: String, toDay: String, callback: (Result<List<DayTotals>>) -> Unit) {
        scope.launch {
            callback(runCatching { reader.daily(Days.parse(fromDay), Days.parse(toDay), stride()) })
        }
    }

    override fun hourlySteps(day: String, callback: (Result<List<HourBucket>>) -> Unit) {
        scope.launch { callback(runCatching { reader.hourly(Days.parse(day)) }) }
    }

    override fun startLiveWalk(options: LiveWalkOptions, callback: (Result<Unit>) -> Unit) {
        // A "health" foreground service needs ACTIVITY_RECOGNITION on Android 14+.
        if (!hasActivityRecognition()) {
            return callback(
                Result.failure(BaraHealthFlutterError(ErrorCodes.NOT_AUTHORIZED, "ACTIVITY_RECOGNITION not granted", null)),
            )
        }
        callback(runCatching { LiveWalkService.start(context, options) })
    }

    override fun stopLiveWalk(callback: (Result<LiveWalkSample?>) -> Unit) {
        val last = LiveWalkBus.current
        LiveWalkService.stop(context)
        callback(Result.success(last))
    }

    override fun enableBackgroundUpdates(config: BackgroundConfig, callback: (Result<Boolean>) -> Unit) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putFloat(KEY_STRIDE, config.strideMeters.toFloat()).apply()
        RefreshWorker.schedule(context, config.strideMeters, config.reloadStepDelta.toInt())
        scope.launch {
            val granted = runCatching { reader.grantedPermissions() }.getOrDefault(emptySet())
            // True when the worker can actually read something in the background.
            callback(
                Result.success(
                    HealthReader.PERMISSION_BACKGROUND in granted ||
                        (reader.stepCounterAvailable && hasActivityRecognition()),
                ),
            )
        }
    }

    override fun openInstallOrUpdate(): Boolean = startSafely { context.startActivity(reader.installIntent()) }

    override fun openHealthSettings(): Boolean = startSafely { context.startActivity(reader.settingsIntent()) }

    // Helpers

    private suspend fun currentAuthorization(): AuthorizationResult {
        val granted = runCatching { reader.grantedPermissions() }.getOrDefault(emptySet())
        fun state(p: String) = if (p in granted) PermissionState.GRANTED else PermissionState.DENIED
        return AuthorizationResult(
            steps = state(HealthReader.PERMISSION_STEPS),
            distance = state(HealthReader.PERMISSION_DISTANCE),
            backgroundRead = state(HealthReader.PERMISSION_BACKGROUND),
            activityRecognition = if (hasActivityRecognition()) PermissionState.GRANTED else PermissionState.DENIED,
        )
    }

    private fun hasActivityRecognition(): Boolean =
        ContextCompat.checkSelfPermission(context, Manifest.permission.ACTIVITY_RECOGNITION) ==
            PackageManager.PERMISSION_GRANTED

    private fun stride(): Double =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getFloat(KEY_STRIDE, RefreshWorker.DEFAULT_STRIDE.toFloat()).toDouble()

    private inline fun startSafely(block: () -> Unit): Boolean = try {
        block()
        true
    } catch (e: ActivityNotFoundException) {
        false
    }

    /**
     * Uses the registry directly (not registerForActivityResult), which is
     * allowed at any point in the lifecycle; the launcher is unregistered as
     * soon as the result arrives.
     */
    private suspend fun <I, O> launchForResult(
        activity: ComponentActivity,
        contract: androidx.activity.result.contract.ActivityResultContract<I, O>,
        input: I,
    ): O = suspendCancellableCoroutine { cont ->
        val key = "bara_health_${requestCounter.incrementAndGet()}"
        var launcher: androidx.activity.result.ActivityResultLauncher<I>? = null
        launcher = activity.activityResultRegistry.register(key, contract) { result ->
            launcher?.unregister()
            if (cont.isActive) cont.resume(result)
        }
        cont.invokeOnCancellation { launcher.unregister() }
        launcher.launch(input)
    }

    private companion object {
        const val PREFS = "bara_health_config"
        const val KEY_STRIDE = "stride"
    }
}
