// android/app/src/main/kotlin/com/rfivesix/trainlibre/MainActivity.kt

package com.rfivesix.trainlibre

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.DocumentsContract
import android.util.Log
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.app.ActivityCompat
import androidx.documentfile.provider.DocumentFile
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.HealthConnectFeatures
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.RestingHeartRateRecord
import androidx.health.connect.client.records.HydrationRecord
import androidx.health.connect.client.records.NutritionRecord
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.WeightRecord
import androidx.health.connect.client.records.BodyFatRecord
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.ExerciseSegment
import androidx.health.connect.client.records.Record
import androidx.health.connect.client.records.metadata.Metadata
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import androidx.health.connect.client.units.Energy
import androidx.health.connect.client.units.Mass
import androidx.health.connect.client.units.Percentage
import androidx.health.connect.client.units.Volume
import com.rfivesix.trainlibre.liveupdate.RestTimerSound
import com.rfivesix.trainlibre.liveupdate.WorkoutLiveActivityBridge
import com.rfivesix.trainlibre.media.ImageOpsPlugin
import com.rfivesix.trainlibre.widgets.HomeWidgetBridge
import com.rfivesix.trainlibre.widgets.WidgetDeepLinks
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File
import java.io.ByteArrayOutputStream
import java.time.Instant
import java.time.ZoneId
import java.time.ZoneOffset

class MainActivity : FlutterActivity() {
    override fun onResume() {
        super.onResume()
        RestTimerSound.appVisible = true
    }

    override fun onPause() {
        RestTimerSound.appVisible = false
        super.onPause()
    }

    private companion object {
        private const val exportDebugTag = "HealthExportHC"
        private const val exportIntervalSeconds = 1L
        private const val maxExportBatchSize = 1000
        private const val quotaRetryAttempts = 2
        private const val quotaRetryBackoffMs = 300L
        private const val REQUEST_CODE_HEALTH_CONNECT_PERMISSIONS = 1001
        private const val REQUEST_CODE_DIRECTORY_PICKER = 1002
    }

    private val healthChannelName = "trainlibre.health/steps"
    private val sleepHealthConnectChannelName = "trainlibre.health/sleep_health_connect"
    private val exportHealthConnectChannelName = "trainlibre.health/export_health_connect"
    private val weightImportHealthConnectChannelName = "trainlibre.health/import_weight_health_connect"
    private val nutritionImportHealthConnectChannelName = "trainlibre.health/import_nutrition_health_connect"
    private val storageChannelName = "trainlibre.storage/saf"
    private val sharedFileChannelName = "trainlibre.app/shared_file"
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingPermissionRequestSet: Set<String>? = null
    private var pendingDirectoryPickerResult: MethodChannel.Result? = null
    private val requiredPermissions = setOf(
        HealthPermission.getReadPermission(StepsRecord::class),
    )
    private val heartRatePermission = HealthPermission.getReadPermission(HeartRateRecord::class)
    private val restingHeartRatePermission = HealthPermission.getReadPermission(RestingHeartRateRecord::class)
    private val pulsePermissions = setOf(heartRatePermission, restingHeartRatePermission)
    private val requiredSleepPermissions = setOf(
        HealthPermission.getReadPermission(SleepSessionRecord::class),
        HealthPermission.getReadPermission(HeartRateRecord::class),
    )
    private val requiredExportPermissions = setOf(
        HealthPermission.getWritePermission(WeightRecord::class),
        HealthPermission.getWritePermission(BodyFatRecord::class),
        HealthPermission.getWritePermission(NutritionRecord::class),
        HealthPermission.getWritePermission(HydrationRecord::class),
        HealthPermission.getWritePermission(ExerciseSessionRecord::class),
    )
    private val requiredWeightImportPermissions = setOf(
        HealthPermission.getReadPermission(WeightRecord::class),
        HealthPermission.getReadPermission(BodyFatRecord::class),
    )
    private val requiredNutritionImportPermissions = setOf(
        HealthPermission.getReadPermission(NutritionRecord::class),
    )
    private val preferredStepsSources = listOf(
        "com.google.android.apps.fitness",
        "com.samsung.android.app.health",
    )

    private val permissionLauncher = object {
        fun launch(permissions: Set<String>) {
            // Use the native ActivityCompat helper instead of generating an unsupported contract intent
            ActivityCompat.requestPermissions(
                this@MainActivity,
                permissions.toTypedArray(),
                REQUEST_CODE_HEALTH_CONNECT_PERMISSIONS
            )
        }
    }

    private val directoryPickerLauncher = object {
        fun launch(input: Uri?) {
            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
            this@MainActivity.startActivityForResult(intent, REQUEST_CODE_DIRECTORY_PICKER)
        }
    }

    private fun handlePermissionResult() {
        val result = pendingPermissionResult ?: return
        val requestedPermissions = pendingPermissionRequestSet ?: requiredPermissions
        pendingPermissionResult = null
        pendingPermissionRequestSet = null
        CoroutineScope(Dispatchers.IO).launch {
            val granted = hasPermissions(requestedPermissions)
            withContext(Dispatchers.Main) {
                result.success(granted)
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_CODE_HEALTH_CONNECT_PERMISSIONS) {
            handlePermissionResult()
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        when (requestCode) {
            REQUEST_CODE_HEALTH_CONNECT_PERMISSIONS -> {
                handlePermissionResult()
            }
            REQUEST_CODE_DIRECTORY_PICKER -> {
                val result = pendingDirectoryPickerResult ?: return
                pendingDirectoryPickerResult = null
                val uri = data?.data
                if (uri == null || resultCode != Activity.RESULT_OK) {
                    result.success(null)
                    return
                }
                try {
                    val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or
                        Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                    contentResolver.takePersistableUriPermission(uri, flags)
                } catch (_: Exception) {
                    // Persistable permission is best-effort (some providers may reject it).
                }
                result.success(
                    mapOf(
                        "treeUri" to uri.toString(),
                        "displayPath" to treeUriToDisplayPath(uri),
                    ),
                )
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ImageOpsPlugin.channelName,
        ).setMethodCallHandler { call, result ->
            ImageOpsPlugin.handle(call, result)
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            weightImportHealthConnectChannelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getStatus" -> handleWeightImportStatus(result)
                "requestPermissions" -> handleWeightImportPermissions(result)
                "readWeights" -> handleReadWeights(call, result)
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            nutritionImportHealthConnectChannelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getStatus" -> handleNutritionImportStatus(result)
                "requestPermissions" -> handleNutritionImportPermissions(result)
                "readNutritionDays" -> handleReadNutritionDays(call, result)
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            healthChannelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getAvailability" -> handleAvailability(result)
                "requestPermissions" -> handleRequestPermissions(result)
                "requestHeartRatePermissions" -> handleRequestHeartRatePermissions(result)
                "checkHeartRatePermissions" -> handleCheckHeartRatePermissions(result)
                "readStepSegments" -> handleReadSegments(call, result)
                "readHeartRateSamples" -> handleReadHeartRateSamples(call, result)
                "readRestingHeartRateSamples" -> handleReadRestingHeartRateSamples(call, result)
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            sleepHealthConnectChannelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getAvailability" -> handleSleepAvailability(result)
                "checkPermissions" -> handleSleepCheckPermissions(result)
                "requestPermissions" -> handleSleepRequestPermissions(result)
                "readSleepAndHeartRate" -> handleReadSleepAndHeartRate(call, result)
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            exportHealthConnectChannelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getAvailability" -> handleSleepAvailability(result)
                "requestPermissions" -> handleExportRequestPermissions(result)
                "writeMeasurement" -> handleWriteMeasurement(call, result)
                "writeMeasurementsBatch" -> handleWriteMeasurementsBatch(call, result)
                "writeNutrition" -> handleWriteNutrition(call, result)
                "writeNutritionBatch" -> handleWriteNutritionBatch(call, result)
                "writeHydration" -> handleWriteHydration(call, result)
                "writeHydrationBatch" -> handleWriteHydrationBatch(call, result)
                "writeWorkout" -> handleWriteWorkout(call, result)
                "writeWorkoutsBatch" -> handleWriteWorkoutsBatch(call, result)
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            storageChannelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "pickDirectory" -> handlePickDirectory(result)
                "writeFileToTree" -> handleWriteFileToTree(call, result)
                "pruneAutoBackupsInTree" -> handlePruneAutoBackupsInTree(call, result)
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            sharedFileChannelName,
        ).setMethodCallHandler { call, result ->
            if (call.method != "readJson") {
                result.notImplemented()
            } else {
                val uri = call.argument<String>("uri")?.let { Uri.parse(it) }
                if (uri == null || uri.scheme != "content") {
                    result.error("invalid_uri", "Expected a shared content URI", null)
                } else {
                    CoroutineScope(Dispatchers.IO).launch {
                        try {
                            val stream = contentResolver.openInputStream(uri)
                                ?: throw IllegalArgumentException("Cannot open shared file")
                            val output = ByteArrayOutputStream()
                            stream.use { input ->
                                val buffer = ByteArray(8192)
                                while (true) {
                                    val count = input.read(buffer)
                                    if (count < 0) break
                                    if (output.size() + count > 5 * 1024 * 1024) {
                                        throw IllegalArgumentException("Shared file is too large")
                                    }
                                    output.write(buffer, 0, count)
                                }
                            }
                            withContext(Dispatchers.Main) {
                                result.success(output.toString(Charsets.UTF_8.name()))
                            }
                        } catch (error: Exception) {
                            withContext(Dispatchers.Main) {
                                result.error("read_failed", error.message, null)
                            }
                        }
                    }
                }
            }
        }

        val homeWidgetBridge = HomeWidgetBridge(applicationContext)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            HomeWidgetBridge.CHANNEL_NAME,
        ).setMethodCallHandler(homeWidgetBridge::handle)

        val liveActivityBridge = WorkoutLiveActivityBridge(applicationContext)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            WorkoutLiveActivityBridge.CHANNEL_NAME,
        ).setMethodCallHandler(liveActivityBridge::handle)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AppIconManager.CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            AppIconManager.handle(applicationContext, call, result)
        }

        // The engine only exists now, so a widget tap that launched the app has
        // been waiting in the intent since onCreate.
        deliverIncomingLink(flutterEngine, intent)
    }

    /**
     * A widget tap while the app is already running.
     *
     * `singleTop` means the running instance is reused rather than a second one
     * created, and the new intent arrives here instead of in `onCreate`.
     */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        flutterEngine?.let { deliverIncomingLink(it, intent) }
    }

    /**
     * Hands a `trainlibre://` URL to Dart's `didPushRouteInformation`.
     *
     * Deliberately not Flutter's own `flutter_deeplinking_enabled`: that would
     * put the framework in charge of every incoming intent and change how the
     * app routes in general. Pushing the route directly reaches the handler
     * `lib/main.dart` already runs for the iOS widgets, so both platforms end up
     * in the same place and no Dart code has to know which one it is on.
     */
    private fun deliverIncomingLink(engine: FlutterEngine, intent: Intent?) {
        if (intent == null) return
        val uri = intent.data
        if (uri != null && (
                uri.scheme == WidgetDeepLinks.SCHEME ||
                (uri.scheme == "https" && uri.host == "trainlibre.com" &&
                    (uri.path == "/share" || uri.path == "/share/"))
            )) {
            engine.navigationChannel.pushRouteInformation(uri.toString())
            return
        }
        val fileUri = when (intent.action) {
            Intent.ACTION_SEND -> intent.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri
            Intent.ACTION_VIEW -> uri?.takeIf { it.scheme == "content" }
            else -> null
        } ?: return
        engine.navigationChannel.pushRouteInformation(
            "trainlibre://share-file?uri=${Uri.encode(fileUri.toString())}"
        )
    }

    private fun handleAvailability(result: MethodChannel.Result) {
        val status = HealthConnectClient.getSdkStatus(this)
        result.success(status == HealthConnectClient.SDK_AVAILABLE)
    }

    private fun handleRequestPermissions(result: MethodChannel.Result) {
        val status = HealthConnectClient.getSdkStatus(this)
        if (status != HealthConnectClient.SDK_AVAILABLE) {
            result.error("not_available", "Health Connect not available", null)
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            val alreadyGranted = hasPermissions(requiredPermissions)
            if (alreadyGranted) {
                withContext(Dispatchers.Main) { result.success(true) }
                return@launch
            }

            withContext(Dispatchers.Main) {
                pendingPermissionResult = result
                pendingPermissionRequestSet = requiredPermissions
                permissionLauncher.launch(requiredPermissions)
            }
        }
    }

    private fun handleRequestHeartRatePermissions(result: MethodChannel.Result) {
        val status = HealthConnectClient.getSdkStatus(this)
        if (status != HealthConnectClient.SDK_AVAILABLE) {
            result.error("not_available", "Health Connect not available", null)
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            val alreadyGranted = hasPermissions(pulsePermissions)
            if (alreadyGranted) {
                withContext(Dispatchers.Main) { result.success(true) }
                return@launch
            }

            withContext(Dispatchers.Main) {
                pendingPermissionResult = object : MethodChannel.Result by result {
                    override fun success(value: Any?) {
                        if (value == true) {
                            result.success(true)
                            return
                        }
                        CoroutineScope(Dispatchers.IO).launch {
                            val granted = HealthConnectClient.getOrCreate(this@MainActivity)
                                .permissionController.getGrantedPermissions()
                            val hasAccess = granted.any { it in pulsePermissions }
                            withContext(Dispatchers.Main) { result.success(hasAccess) }
                        }
                    }
                }
                pendingPermissionRequestSet = pulsePermissions
                permissionLauncher.launch(pulsePermissions)
            }
        }
    }

    private fun handleCheckHeartRatePermissions(result: MethodChannel.Result) {
        when (HealthConnectClient.getSdkStatus(this)) {
            HealthConnectClient.SDK_AVAILABLE -> Unit
            HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED -> {
                result.success("not_installed")
                return
            }
            else -> {
                result.success("unavailable")
                return
            }
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val granted = HealthConnectClient.getOrCreate(this@MainActivity)
                    .permissionController.getGrantedPermissions()
                val status = when {
                    granted.containsAll(pulsePermissions) -> "ready"
                    granted.any { it in pulsePermissions } -> "partial"
                    else -> "denied"
                }
                withContext(Dispatchers.Main) { result.success(status) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) { result.error("query_failed", e.message, null) }
            }
        }
    }

    private fun handleSleepAvailability(result: MethodChannel.Result) {
        val status = HealthConnectClient.getSdkStatus(this)
        val mapped = when (status) {
            HealthConnectClient.SDK_AVAILABLE -> "available"
            HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED -> "not_installed"
            else -> "unavailable"
        }
        result.success(mapped)
    }

    private fun handleSleepCheckPermissions(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            val status = HealthConnectClient.getSdkStatus(this@MainActivity)
            if (status != HealthConnectClient.SDK_AVAILABLE) {
                withContext(Dispatchers.Main) {
                    result.success(
                        mapOf(
                            "sleepGranted" to false,
                            "heartRateGranted" to false,
                        ),
                    )
                }
                return@launch
            }
            val granted = HealthConnectClient.getOrCreate(this@MainActivity)
                .permissionController
                .getGrantedPermissions()
            withContext(Dispatchers.Main) {
                result.success(
                    mapOf(
                        "sleepGranted" to granted.contains(
                            HealthPermission.getReadPermission(SleepSessionRecord::class),
                        ),
                        "heartRateGranted" to granted.contains(
                            HealthPermission.getReadPermission(HeartRateRecord::class),
                        ),
                    ),
                )
            }
        }
    }

    private fun handleSleepRequestPermissions(result: MethodChannel.Result) {
        val status = HealthConnectClient.getSdkStatus(this)
        if (status != HealthConnectClient.SDK_AVAILABLE) {
            result.error("not_available", "Health Connect not available", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            val granted = HealthConnectClient.getOrCreate(this@MainActivity)
                .permissionController
                .getGrantedPermissions()
            if (granted.containsAll(requiredSleepPermissions)) {
                withContext(Dispatchers.Main) {
                    result.success(
                        mapOf(
                            "sleepGranted" to true,
                            "heartRateGranted" to true,
                        ),
                    )
                }
                return@launch
            }
            withContext(Dispatchers.Main) {
                pendingPermissionResult = object : MethodChannel.Result {
                    override fun success(res: Any?) {
                        CoroutineScope(Dispatchers.IO).launch {
                            val current = HealthConnectClient.getOrCreate(this@MainActivity)
                                .permissionController
                                .getGrantedPermissions()
                            withContext(Dispatchers.Main) {
                                result.success(
                                    mapOf(
                                        "sleepGranted" to current.contains(
                                            HealthPermission.getReadPermission(SleepSessionRecord::class),
                                        ),
                                        "heartRateGranted" to current.contains(
                                            HealthPermission.getReadPermission(HeartRateRecord::class),
                                        ),
                                    ),
                                )
                            }
                        }
                    }
                    override fun error(code: String, message: String?, details: Any?) {
                        result.error(code, message, details)
                    }
                    override fun notImplemented() {
                        result.notImplemented()
                    }
                }
                pendingPermissionRequestSet = requiredSleepPermissions
                permissionLauncher.launch(requiredSleepPermissions)
            }
        }
    }

    private fun handleExportRequestPermissions(result: MethodChannel.Result) {
        val status = HealthConnectClient.getSdkStatus(this)
        if (status != HealthConnectClient.SDK_AVAILABLE) {
            result.error("not_available", "Health Connect not available", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            val granted = HealthConnectClient.getOrCreate(this@MainActivity)
                .permissionController
                .getGrantedPermissions()
            if (granted.containsAll(requiredExportPermissions)) {
                withContext(Dispatchers.Main) { result.success(true) }
                return@launch
            }
            withContext(Dispatchers.Main) {
                pendingPermissionResult = object : MethodChannel.Result {
                    override fun success(res: Any?) {
                        CoroutineScope(Dispatchers.IO).launch {
                            val current = HealthConnectClient.getOrCreate(this@MainActivity)
                                .permissionController
                                .getGrantedPermissions()
                            withContext(Dispatchers.Main) {
                                result.success(current.containsAll(requiredExportPermissions))
                            }
                        }
                    }
                    override fun error(code: String, message: String?, details: Any?) {
                        result.error(code, message, details)
                    }
                    override fun notImplemented() {
                        result.notImplemented()
                    }
                }
                pendingPermissionRequestSet = requiredExportPermissions
                permissionLauncher.launch(requiredExportPermissions)
            }
        }
    }

    /**
     * Weight imports are intentionally separate from export permissions.  The
     * history permission is an optional Health Connect feature, so callers can
     * distinguish a complete import from the mandatory 30-day fallback.
     */
    private fun handleWeightImportStatus(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            val status = HealthConnectClient.getSdkStatus(this@MainActivity)
            if (status != HealthConnectClient.SDK_AVAILABLE) {
                withContext(Dispatchers.Main) {
                    result.success(mapOf("available" to false, "historyAvailable" to false, "readGranted" to false, "historyGranted" to false))
                }
                return@launch
            }
            val client = HealthConnectClient.getOrCreate(this@MainActivity)
            val granted = client.permissionController.getGrantedPermissions()
            val historyAvailable = client.features.getFeatureStatus(
                HealthConnectFeatures.FEATURE_READ_HEALTH_DATA_HISTORY,
            ) == HealthConnectFeatures.FEATURE_STATUS_AVAILABLE
            withContext(Dispatchers.Main) {
                result.success(mapOf(
                    "available" to true,
                    "historyAvailable" to historyAvailable,
                    "readGranted" to granted.containsAll(requiredWeightImportPermissions),
                    "historyGranted" to granted.contains(HealthPermission.PERMISSION_READ_HEALTH_DATA_HISTORY),
                ))
            }
        }
    }

    private fun handleWeightImportPermissions(result: MethodChannel.Result) {
        if (HealthConnectClient.getSdkStatus(this) != HealthConnectClient.SDK_AVAILABLE) {
            result.error("not_available", "Health Connect not available", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            val client = HealthConnectClient.getOrCreate(this@MainActivity)
            val historyAvailable = client.features.getFeatureStatus(
                HealthConnectFeatures.FEATURE_READ_HEALTH_DATA_HISTORY,
            ) == HealthConnectFeatures.FEATURE_STATUS_AVAILABLE
            val requested = requiredWeightImportPermissions + if (historyAvailable) {
                setOf(HealthPermission.PERMISSION_READ_HEALTH_DATA_HISTORY)
            } else emptySet()
            val granted = client.permissionController.getGrantedPermissions()
            if (granted.containsAll(requested)) {
                withContext(Dispatchers.Main) { result.success(true) }
                return@launch
            }
            withContext(Dispatchers.Main) {
                pendingPermissionResult = object : MethodChannel.Result {
                    override fun success(res: Any?) {
                        CoroutineScope(Dispatchers.IO).launch {
                            val current = HealthConnectClient.getOrCreate(this@MainActivity)
                                .permissionController.getGrantedPermissions()
                            withContext(Dispatchers.Main) {
                                // Reading weights is useful even when the optional history
                                // permission was declined; Dart exposes that as limited mode.
                                result.success(current.containsAll(requiredWeightImportPermissions))
                            }
                        }
                    }
                    override fun error(code: String, message: String?, details: Any?) = result.error(code, message, details)
                    override fun notImplemented() = result.notImplemented()
                }
                pendingPermissionRequestSet = requested
                permissionLauncher.launch(requested)
            }
        }
    }

    private fun handleReadWeights(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        val fromIso = args["fromUtcIso"] as? String
        val toIso = args["toUtcIso"] as? String
        if (fromIso == null || toIso == null) {
            result.error("invalid_args", "Weight import requires a time range", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val granted = client.permissionController.getGrantedPermissions()
                if (!granted.containsAll(requiredWeightImportPermissions)) {
                    withContext(Dispatchers.Main) { result.error("permission_denied", "Weight read permission not granted", null) }
                    return@launch
                }
                val from = Instant.parse(fromIso)
                val to = Instant.parse(toIso)
                val rows = mutableListOf<Map<String, Any?>>()
                var pageToken: String? = null
                do {
                    val response = client.readRecords(
                        ReadRecordsRequest(
                            recordType = WeightRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(from, to),
                            pageToken = pageToken,
                        ),
                    )
                    response.records.forEach { record ->
                        // Do not import our own exported values back into the local
                        // measurements table.
                        if (record.metadata.dataOrigin.packageName != applicationContext.packageName) {
                            rows.add(mapOf(
                                "recordId" to record.metadata.id,
                                "lastModifiedAtUtcIso" to record.metadata.lastModifiedTime.toString(),
                                "timestampUtcIso" to record.time.toString(),
                                "zoneOffsetMinutes" to record.zoneOffset?.totalSeconds?.div(60),
                                "weightKg" to record.weight.inKilograms,
                                "measurementType" to "weight",
                                "unit" to "kg",
                                "sourcePackageName" to record.metadata.dataOrigin.packageName,
                            ))
                        }
                    }
                    pageToken = response.pageToken
                } while (!pageToken.isNullOrEmpty())
                pageToken = null
                do {
                    val response = client.readRecords(
                        ReadRecordsRequest(
                            recordType = BodyFatRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(from, to),
                            pageToken = pageToken,
                        ),
                    )
                    response.records.forEach { record ->
                        if (record.metadata.dataOrigin.packageName != applicationContext.packageName) {
                            rows.add(mapOf(
                                "recordId" to record.metadata.id,
                                "lastModifiedAtUtcIso" to record.metadata.lastModifiedTime.toString(),
                                "timestampUtcIso" to record.time.toString(),
                                "value" to record.percentage.value,
                                "measurementType" to "fat_percent",
                                "unit" to "%",
                                "sourcePackageName" to record.metadata.dataOrigin.packageName,
                            ))
                        }
                    }
                    pageToken = response.pageToken
                } while (!pageToken.isNullOrEmpty())
                withContext(Dispatchers.Main) { result.success(rows) }
            } catch (e: SecurityException) {
                withContext(Dispatchers.Main) { result.error("permission_denied", e.message, null) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) { result.error("read_failed", e.message, null) }
            }
        }
    }

    private fun handleNutritionImportStatus(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            val available = HealthConnectClient.getSdkStatus(this@MainActivity) ==
                HealthConnectClient.SDK_AVAILABLE
            if (!available) {
                withContext(Dispatchers.Main) {
                    result.success(mapOf(
                        "available" to false,
                        "readGranted" to false,
                        "historyAvailable" to false,
                        "historyGranted" to false,
                    ))
                }
                return@launch
            }
            val client = HealthConnectClient.getOrCreate(this@MainActivity)
            val granted = client.permissionController.getGrantedPermissions()
            val historyAvailable = client.features.getFeatureStatus(
                HealthConnectFeatures.FEATURE_READ_HEALTH_DATA_HISTORY,
            ) == HealthConnectFeatures.FEATURE_STATUS_AVAILABLE
            withContext(Dispatchers.Main) {
                result.success(mapOf(
                    "available" to true,
                    "readGranted" to granted.containsAll(requiredNutritionImportPermissions),
                    "historyAvailable" to historyAvailable,
                    "historyGranted" to granted.contains(HealthPermission.PERMISSION_READ_HEALTH_DATA_HISTORY),
                ))
            }
        }
    }

    private fun handleNutritionImportPermissions(result: MethodChannel.Result) {
        if (HealthConnectClient.getSdkStatus(this) != HealthConnectClient.SDK_AVAILABLE) {
            result.error("not_available", "Health Connect not available", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            val client = HealthConnectClient.getOrCreate(this@MainActivity)
            val historyAvailable = client.features.getFeatureStatus(
                HealthConnectFeatures.FEATURE_READ_HEALTH_DATA_HISTORY,
            ) == HealthConnectFeatures.FEATURE_STATUS_AVAILABLE
            val requested = requiredNutritionImportPermissions + if (historyAvailable) {
                setOf(HealthPermission.PERMISSION_READ_HEALTH_DATA_HISTORY)
            } else emptySet()
            if (client.permissionController.getGrantedPermissions().containsAll(requested)) {
                withContext(Dispatchers.Main) { result.success(true) }
                return@launch
            }
            withContext(Dispatchers.Main) {
                pendingPermissionResult = object : MethodChannel.Result {
                    override fun success(res: Any?) {
                        CoroutineScope(Dispatchers.IO).launch {
                            val current = HealthConnectClient.getOrCreate(this@MainActivity)
                                .permissionController.getGrantedPermissions()
                            withContext(Dispatchers.Main) {
                                result.success(current.containsAll(requiredNutritionImportPermissions))
                            }
                        }
                    }
                    override fun error(code: String, message: String?, details: Any?) = result.error(code, message, details)
                    override fun notImplemented() = result.notImplemented()
                }
                pendingPermissionRequestSet = requested
                permissionLauncher.launch(requested)
            }
        }
    }

    private fun handleReadNutritionDays(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        val fromIso = args["fromUtcIso"] as? String
        val toIso = args["toUtcIso"] as? String
        if (fromIso == null || toIso == null) {
            result.error("invalid_args", "Nutrition import requires a time range", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                if (!client.permissionController.getGrantedPermissions()
                        .containsAll(requiredNutritionImportPermissions)) {
                    withContext(Dispatchers.Main) {
                        result.error("permission_denied", "Nutrition read permission not granted", null)
                    }
                    return@launch
                }
                val from = Instant.parse(fromIso)
                val to = Instant.parse(toIso)
                val days = sortedMapOf<String, MutableMap<String, Double>>()
                var pageToken: String? = null
                do {
                    val response = client.readRecords(
                        ReadRecordsRequest(
                            recordType = NutritionRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(from, to),
                            pageToken = pageToken,
                        ),
                    )
                    response.records.forEach { record ->
                        if (record.metadata.dataOrigin.packageName == applicationContext.packageName) return@forEach
                        val day = record.startTime.atZone(ZoneId.systemDefault()).toLocalDate().toString()
                        val totals = days.getOrPut(day) { mutableMapOf() }
                        fun add(key: String, value: Double?) {
                            if (value != null && value.isFinite()) totals[key] = (totals[key] ?: 0.0) + value
                        }
                        add("calories", record.energy?.inKilocalories)
                        add("protein", record.protein?.inGrams)
                        add("carbs", record.totalCarbohydrate?.inGrams)
                        add("fat", record.totalFat?.inGrams)
                        add("sugar", record.sugar?.inGrams)
                        add("fiber", record.dietaryFiber?.inGrams)
                        add("salt", record.sodium?.inGrams?.times(2.5))
                    }
                    pageToken = response.pageToken
                } while (!pageToken.isNullOrEmpty())
                val rows = days.map { (day, totals) ->
                    mapOf(
                        "day" to day,
                        "calories" to (totals["calories"] ?: 0.0),
                        "protein" to (totals["protein"] ?: 0.0),
                        "carbs" to (totals["carbs"] ?: 0.0),
                        "fat" to (totals["fat"] ?: 0.0),
                        "sugar" to totals["sugar"],
                        "fiber" to totals["fiber"],
                        "salt" to totals["salt"],
                    )
                }
                withContext(Dispatchers.Main) { result.success(rows) }
            } catch (e: SecurityException) {
                withContext(Dispatchers.Main) { result.error("permission_denied", e.message, null) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) { result.error("read_failed", e.message, null) }
            }
        }
    }

    private fun handleReadSleepAndHeartRate(call: MethodCall, result: MethodChannel.Result) {
        val status = HealthConnectClient.getSdkStatus(this)
        if (status != HealthConnectClient.SDK_AVAILABLE) {
            result.error("not_available", "Health Connect not available", null)
            return
        }

        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        val fromIso = args["fromUtcIso"] as? String
        val toIso = args["toUtcIso"] as? String
        if (fromIso == null || toIso == null) {
            result.success(
                mapOf(
                    "sessions" to emptyList<Map<String, Any?>>(),
                    "stageSegments" to emptyList<Map<String, Any?>>(),
                    "heartRateSamples" to emptyList<Map<String, Any?>>(),
                ),
            )
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            val hasPermission = hasPermissions(requiredSleepPermissions)
            if (!hasPermission) {
                withContext(Dispatchers.Main) {
                    result.error("permission_denied", "Permissions not granted", null)
                }
                return@launch
            }

            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val from = Instant.parse(fromIso)
                val to = Instant.parse(toIso)

                val sessionsRecords = mutableListOf<SleepSessionRecord>()
                var sessionsPageToken: String? = null
                do {
                    val sessionsResponse = client.readRecords(
                        ReadRecordsRequest(
                            recordType = SleepSessionRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(from, to),
                            pageToken = sessionsPageToken,
                        ),
                    )
                    sessionsRecords.addAll(sessionsResponse.records)
                    sessionsPageToken = sessionsResponse.pageToken
                } while (sessionsPageToken != null)

                val hrFrom = sessionsRecords.minOfOrNull { it.startTime }
                    ?.minusSeconds(24 * 60 * 60)
                    ?: from
                val hrTo = sessionsRecords.maxOfOrNull { it.endTime }
                    ?.plusSeconds(24 * 60 * 60)
                    ?: to

                val hrRecords = mutableListOf<HeartRateRecord>()
                var hrPageToken: String? = null
                do {
                    val hrResponse = client.readRecords(
                        ReadRecordsRequest(
                            recordType = HeartRateRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(hrFrom, hrTo),
                            pageToken = hrPageToken,
                        ),
                    )
                    hrRecords.addAll(hrResponse.records)
                    hrPageToken = hrResponse.pageToken
                } while (hrPageToken != null)

                val sessions = sessionsRecords.map { record ->
                    mapOf(
                        "recordId" to record.metadata.id,
                        "startAtUtcIso" to record.startTime.toString(),
                        "endAtUtcIso" to record.endTime.toString(),
                        "platformSessionType" to "sleep",
                        "sourcePlatform" to "google_health_connect",
                        "sourceAppId" to record.metadata.dataOrigin.packageName,
                        "sourceRecordHash" to record.metadata.id,
                    )
                }

                val stageSegments = sessionsRecords.flatMap { record ->
                    record.stages.mapIndexed { index, stage ->
                        mapOf(
                            "recordId" to "${record.metadata.id}-$index",
                            "sessionRecordId" to record.metadata.id,
                            "startAtUtcIso" to stage.startTime.toString(),
                            "endAtUtcIso" to stage.endTime.toString(),
                            "platformStage" to mapSleepStage(stage.stage),
                            "sourcePlatform" to "google_health_connect",
                            "sourceAppId" to record.metadata.dataOrigin.packageName,
                            "sourceRecordHash" to "${record.metadata.id}-$index",
                        )
                    }
                }

                val hrRows = hrRecords.flatMap { record ->
                    record.samples.mapIndexedNotNull { index, sample ->
                        val sessionId = sessionsRecords.firstOrNull {
                            sample.time in it.startTime..it.endTime
                        }?.metadata?.id ?: return@mapIndexedNotNull null
                        mapOf(
                            "recordId" to "${record.metadata.id}-$index",
                            "sessionRecordId" to sessionId,
                            "sampledAtUtcIso" to sample.time.toString(),
                            "bpm" to sample.beatsPerMinute.toDouble(),
                            "sourcePlatform" to "google_health_connect",
                            "sourceAppId" to record.metadata.dataOrigin.packageName,
                            "sourceRecordHash" to "${record.metadata.id}-$index",
                        )
                    }
                }

                withContext(Dispatchers.Main) {
                    result.success(
                        mapOf(
                            "sessions" to sessions,
                            "stageSegments" to stageSegments,
                            "heartRateSamples" to hrRows,
                        ),
                    )
                }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error("query_failed", e.message, null)
                }
            }
        }
    }

    private fun handleWriteMeasurement(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        val typeRaw = args["type"] as? String
        if (typeRaw == null) {
            result.error("invalid_args", "Invalid measurement payload", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val record = buildMeasurementRecord(args)
                if (typeRaw == "bmi") {
                    withContext(Dispatchers.Main) {
                        result.error(
                            "unsupported_type",
                            "BMI export is not supported by Android Health Connect writer",
                            null,
                        )
                    }
                    return@launch
                }
                if (typeRaw == "bodyFatPercentage") {
                    val value = (args["value"] as Number).toDouble()
                    logExportDebug(
                        "BodyFat write sourceType=$typeRaw rawValue=$value normalizedPercent=${normalizeBodyFatPercent(value)}",
                    )
                }
                if (record == null) {
                    withContext(Dispatchers.Main) {
                        result.error("invalid_args", "Unsupported measurement type", null)
                    }
                    return@launch
                }
                insertRecordsWithQuotaBackoff(client, listOf(record), "measurement")
                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error(writeErrorCode(e), e.message, null)
                }
            }
        }
    }

    private fun handleWriteMeasurementsBatch(call: MethodCall, result: MethodChannel.Result) {
        val recordsRaw = extractBatchPayloadRecords(call)
        if (recordsRaw == null) {
            result.error("invalid_args", "Invalid measurement batch payload", null)
            return
        }
        if (recordsRaw.size > maxExportBatchSize) {
            result.error("invalid_args", "Measurement batch exceeds $maxExportBatchSize", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val mapped = recordsRaw.mapIndexed { index, payload ->
                    buildMeasurementRecord(payload) ?: throw IllegalArgumentException(
                        "Unsupported measurement payload at index $index",
                    )
                }
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                insertRecordsWithQuotaBackoff(client, mapped, "measurement_batch")
                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error(writeErrorCode(e), e.message, null)
                }
            }
        }
    }

    private fun handleWriteNutrition(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        val timestampIso = args["timestampUtcIso"] as? String
        val zoneOffsetMinutes = (args["zoneOffsetMinutes"] as? Number)?.toInt()
        if (timestampIso == null) {
            result.error("invalid_args", "Invalid nutrition payload", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val at = Instant.parse(timestampIso)
                val end = at.plusSeconds(exportIntervalSeconds)
                val zoneOffset = toZoneOffset(zoneOffsetMinutes)

                val calories = sanitizeNutritionField(args, "caloriesKcal", max = 100_000.0)
                val protein = sanitizeNutritionField(args, "proteinGrams", max = 100_000.0)
                val carbs = sanitizeNutritionField(args, "carbsGrams", max = 100_000.0)
                val fat = sanitizeNutritionField(args, "fatGrams", max = 100_000.0)
                val fiber = sanitizeNutritionField(args, "fiberGrams", max = 100_000.0)
                val sugar = sanitizeNutritionField(args, "sugarGrams", max = 100_000.0)
                val sodium = sanitizeNutritionField(args, "sodiumGrams", max = 100.0)

                val attemptedPayload = linkedMapOf<String, Double>()
                calories?.let { attemptedPayload["caloriesKcal"] = it }
                protein?.let { attemptedPayload["proteinGrams"] = it }
                carbs?.let { attemptedPayload["carbsGrams"] = it }
                fat?.let { attemptedPayload["fatGrams"] = it }
                fiber?.let { attemptedPayload["fiberGrams"] = it }
                sugar?.let { attemptedPayload["sugarGrams"] = it }
                sodium?.let { attemptedPayload["sodiumGrams"] = it }

                if (attemptedPayload.isEmpty()) {
                    withContext(Dispatchers.Main) {
                        result.error(
                            "invalid_args",
                            "Nutrition payload has no valid fields after sanitization",
                            null,
                        )
                    }
                    return@launch
                }

                logExportDebug("Nutrition attempt payload=$attemptedPayload at=$timestampIso")

                val record = NutritionRecord(
                    startTime = at,
                    startZoneOffset = zoneOffset,
                    endTime = end,
                    endZoneOffset = zoneOffset,
                    metadata = exportMetadata(args),
                    energy = calories?.let(Energy::kilocalories),
                    protein = protein?.let(Mass::grams),
                    totalCarbohydrate = carbs?.let(Mass::grams),
                    totalFat = fat?.let(Mass::grams),
                    dietaryFiber = fiber?.let(Mass::grams),
                    sugar = sugar?.let(Mass::grams),
                    sodium = sodium?.let(Mass::grams),
                )
                try {
                    insertRecordsWithQuotaBackoff(client, listOf(record), "nutrition")
                    withContext(Dispatchers.Main) { result.success(true) }
                } catch (e: Exception) {
                    if (isPermissionError(e) || isQuotaExceededError(e)) {
                        withContext(Dispatchers.Main) {
                            result.error(writeErrorCode(e), e.message, null)
                        }
                        return@launch
                    }
                    val hasOptionalFields = fiber != null || sugar != null || sodium != null
                    logExportError("Nutrition write failed payload=$attemptedPayload", e)
                    if (!hasOptionalFields) {
                        withContext(Dispatchers.Main) {
                            result.error("write_failed", e.message, null)
                        }
                        return@launch
                    }

                    val fallbackPayload = linkedMapOf<String, Double>()
                    calories?.let { fallbackPayload["caloriesKcal"] = it }
                    protein?.let { fallbackPayload["proteinGrams"] = it }
                    carbs?.let { fallbackPayload["carbsGrams"] = it }
                    fat?.let { fallbackPayload["fatGrams"] = it }

                    if (fallbackPayload.isEmpty()) {
                        withContext(Dispatchers.Main) {
                            result.error("write_failed", e.message, null)
                        }
                        return@launch
                    }

                    logExportDebug(
                        "Nutrition retry macros-only payload=$fallbackPayload dropped=[fiberGrams,sugarGrams,sodiumGrams]",
                    )
                    try {
                        val fallbackRecord = NutritionRecord(
                            startTime = at,
                            startZoneOffset = zoneOffset,
                            endTime = end,
                            endZoneOffset = zoneOffset,
                            metadata = exportMetadata(args),
                            energy = calories?.let(Energy::kilocalories),
                            protein = protein?.let(Mass::grams),
                            totalCarbohydrate = carbs?.let(Mass::grams),
                            totalFat = fat?.let(Mass::grams),
                        )
                        insertRecordsWithQuotaBackoff(client, listOf(fallbackRecord), "nutrition_fallback")
                        logExportDebug(
                            "Nutrition retry succeeded with macros-only payload; optional fields likely caused validation failure",
                        )
                        withContext(Dispatchers.Main) { result.success(true) }
                    } catch (fallbackError: Exception) {
                        logExportError(
                            "Nutrition retry failed payload=$fallbackPayload",
                            fallbackError,
                        )
                        val combined =
                            "initial=${e.message ?: "unknown"}; fallback=${fallbackError.message ?: "unknown"}"
                        withContext(Dispatchers.Main) {
                            result.error(writeErrorCode(fallbackError), combined, null)
                        }
                    }
                }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error(writeErrorCode(e), e.message, null)
                }
            }
        }
    }

    private fun handleWriteNutritionBatch(call: MethodCall, result: MethodChannel.Result) {
        val recordsRaw = extractBatchPayloadRecords(call)
        if (recordsRaw == null) {
            result.error("invalid_args", "Invalid nutrition batch payload", null)
            return
        }
        if (recordsRaw.size > maxExportBatchSize) {
            result.error("invalid_args", "Nutrition batch exceeds $maxExportBatchSize", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val primaryRecords = recordsRaw.mapIndexed { index, payload ->
                    buildNutritionRecord(payload, includeOptionalFields = true) ?: throw IllegalArgumentException(
                        "Invalid nutrition payload at index $index",
                    )
                }
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                try {
                    insertRecordsWithQuotaBackoff(client, primaryRecords, "nutrition_batch")
                } catch (e: Exception) {
                    if (isPermissionError(e) || isQuotaExceededError(e)) throw e
                    val fallbackRecords = recordsRaw.mapIndexed { index, payload ->
                        buildNutritionRecord(payload, includeOptionalFields = false) ?: throw IllegalArgumentException(
                            "Invalid nutrition fallback payload at index $index",
                        )
                    }
                    insertRecordsWithQuotaBackoff(client, fallbackRecords, "nutrition_batch_fallback")
                }
                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error(writeErrorCode(e), e.message, null)
                }
            }
        }
    }

    private fun handleWriteHydration(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        val liters = (args["volumeLiters"] as? Number)?.toDouble()
        if (liters == null) {
            result.error("invalid_args", "Invalid hydration payload", null)
            return
        }
        if (!liters.isFinite() || liters < 0.0 || liters > 100.0) {
            result.error("invalid_args", "Hydration volume out of supported range", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val record = buildHydrationRecord(args)
                    ?: throw IllegalArgumentException("Invalid hydration payload")
                logExportDebug("Hydration attempt liters=$liters")
                insertRecordsWithQuotaBackoff(client, listOf(record), "hydration")
                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                logExportError("Hydration write failed liters=$liters", e)
                withContext(Dispatchers.Main) {
                    result.error(writeErrorCode(e), e.message, null)
                }
            }
        }
    }

    private fun handleWriteHydrationBatch(call: MethodCall, result: MethodChannel.Result) {
        val recordsRaw = extractBatchPayloadRecords(call)
        if (recordsRaw == null) {
            result.error("invalid_args", "Invalid hydration batch payload", null)
            return
        }
        if (recordsRaw.size > maxExportBatchSize) {
            result.error("invalid_args", "Hydration batch exceeds $maxExportBatchSize", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val mapped = recordsRaw.mapIndexed { index, payload ->
                    buildHydrationRecord(payload) ?: throw IllegalArgumentException(
                        "Invalid hydration payload at index $index",
                    )
                }
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                insertRecordsWithQuotaBackoff(client, mapped, "hydration_batch")
                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error(writeErrorCode(e), e.message, null)
                }
            }
        }
    }

    private fun sanitizeNutritionField(
        payload: Map<*, *>,
        key: String,
        max: Double,
    ): Double? {
        val raw = payload[key] as? Number ?: return null
        val value = raw.toDouble()
        if (!value.isFinite()) {
            logExportDebug("Nutrition field omitted $key (non-finite)")
            return null
        }
        if (value < 0.0 || value > max) {
            logExportDebug("Nutrition field omitted $key=$value (out-of-range 0..$max)")
            return null
        }
        return value
    }

    private fun normalizeBodyFatPercent(value: Double): Double {
        if (!value.isFinite()) {
            throw IllegalArgumentException("Body fat percentage must be finite")
        }
        val normalized = if (value in 0.0..1.0) value * 100.0 else value
        if (normalized < 0.0 || normalized > 100.0) {
            throw IllegalArgumentException("Body fat percentage must be in 0..100")
        }
        return normalized
    }

    private fun logExportDebug(message: String) {
        val isDebuggable =
            (applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (!isDebuggable) return
        Log.d(exportDebugTag, message)
    }

    private fun logExportError(message: String, error: Throwable) {
        Log.e(exportDebugTag, "$message error=${error.message}", error)
    }

    private fun handleWriteWorkout(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        if (args["startUtcIso"] !is String || args["endUtcIso"] !is String) {
            result.error("invalid_args", "Invalid workout payload", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val record = buildWorkoutRecord(args)
                    ?: throw IllegalArgumentException("Invalid workout payload")
                insertRecordsWithQuotaBackoff(client, listOf(record), "workout")
                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error(writeErrorCode(e), e.message, null)
                }
            }
        }
    }

    private fun handleWriteWorkoutsBatch(call: MethodCall, result: MethodChannel.Result) {
        val recordsRaw = extractBatchPayloadRecords(call)
        if (recordsRaw == null) {
            result.error("invalid_args", "Invalid workout batch payload", null)
            return
        }
        if (recordsRaw.size > maxExportBatchSize) {
            result.error("invalid_args", "Workout batch exceeds $maxExportBatchSize", null)
            return
        }
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val mapped = recordsRaw.mapIndexed { index, payload ->
                    buildWorkoutRecord(payload) ?: throw IllegalArgumentException(
                        "Invalid workout payload at index $index",
                    )
                }
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                insertRecordsWithQuotaBackoff(client, mapped, "workout_batch")
                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error(writeErrorCode(e), e.message, null)
                }
            }
        }
    }

    private fun extractBatchPayloadRecords(call: MethodCall): List<Map<*, *>>? {
        val args = call.arguments as? Map<*, *> ?: return null
        val records = args["records"] as? List<*> ?: return null
        val mapped = mutableListOf<Map<*, *>>()
        for (entry in records) {
            val payload = entry as? Map<*, *> ?: return null
            mapped.add(payload)
        }
        return mapped
    }

    private fun buildMeasurementRecord(args: Map<*, *>): Record? {
        val timestampIso = args["timestampUtcIso"] as? String ?: return null
        val zoneOffsetMinutes = (args["zoneOffsetMinutes"] as? Number)?.toInt()
        val typeRaw = args["type"] as? String ?: return null
        val value = (args["value"] as? Number)?.toDouble() ?: return null
        val at = Instant.parse(timestampIso)
        val zoneOffset = toZoneOffset(zoneOffsetMinutes)
        return when (typeRaw) {
            "weight" -> WeightRecord(
                time = at,
                zoneOffset = zoneOffset,
                weight = Mass.kilograms(value),
                metadata = exportMetadata(args),
            )
            "bodyFatPercentage" -> BodyFatRecord(
                time = at,
                zoneOffset = zoneOffset,
                percentage = Percentage(normalizeBodyFatPercent(value)),
                metadata = exportMetadata(args),
            )
            else -> null
        }
    }

    private fun buildNutritionRecord(
        args: Map<*, *>,
        includeOptionalFields: Boolean,
    ): NutritionRecord? {
        val timestampIso = args["timestampUtcIso"] as? String ?: return null
        val zoneOffsetMinutes = (args["zoneOffsetMinutes"] as? Number)?.toInt()
        val at = Instant.parse(timestampIso)
        val end = at.plusSeconds(exportIntervalSeconds)
        val zoneOffset = toZoneOffset(zoneOffsetMinutes)
        val calories = sanitizeNutritionField(args, "caloriesKcal", max = 100_000.0)
        val protein = sanitizeNutritionField(args, "proteinGrams", max = 100_000.0)
        val carbs = sanitizeNutritionField(args, "carbsGrams", max = 100_000.0)
        val fat = sanitizeNutritionField(args, "fatGrams", max = 100_000.0)
        val fiber = sanitizeNutritionField(args, "fiberGrams", max = 100_000.0)
        val sugar = sanitizeNutritionField(args, "sugarGrams", max = 100_000.0)
        val sodium = sanitizeNutritionField(args, "sodiumGrams", max = 100.0)
        val hasAnyCore = calories != null || protein != null || carbs != null || fat != null
        val hasAnyOptional = fiber != null || sugar != null || sodium != null
        if (!hasAnyCore && (!includeOptionalFields || !hasAnyOptional)) {
            return null
        }
        return NutritionRecord(
            startTime = at,
            startZoneOffset = zoneOffset,
            endTime = end,
            endZoneOffset = zoneOffset,
            metadata = exportMetadata(args),
            energy = calories?.let(Energy::kilocalories),
            protein = protein?.let(Mass::grams),
            totalCarbohydrate = carbs?.let(Mass::grams),
            totalFat = fat?.let(Mass::grams),
            dietaryFiber = if (includeOptionalFields) fiber?.let(Mass::grams) else null,
            sugar = if (includeOptionalFields) sugar?.let(Mass::grams) else null,
            sodium = if (includeOptionalFields) sodium?.let(Mass::grams) else null,
        )
    }

    private fun buildHydrationRecord(args: Map<*, *>): HydrationRecord? {
        val timestampIso = args["timestampUtcIso"] as? String ?: return null
        val zoneOffsetMinutes = (args["zoneOffsetMinutes"] as? Number)?.toInt()
        val liters = (args["volumeLiters"] as? Number)?.toDouble() ?: return null
        if (!liters.isFinite() || liters < 0.0 || liters > 100.0) {
            return null
        }
        val at = Instant.parse(timestampIso)
        val end = at.plusSeconds(exportIntervalSeconds)
        val zoneOffset = toZoneOffset(zoneOffsetMinutes)
        return HydrationRecord(
            startTime = at,
            startZoneOffset = zoneOffset,
            endTime = end,
            endZoneOffset = zoneOffset,
            metadata = exportMetadata(args),
            volume = Volume.liters(liters),
        )
    }

    private fun buildWorkoutRecord(args: Map<*, *>): ExerciseSessionRecord? {
        val startIso = args["startUtcIso"] as? String ?: return null
        val endIso = args["endUtcIso"] as? String ?: return null
        val startZoneOffsetMinutes = (args["startZoneOffsetMinutes"] as? Number)?.toInt()
        val endZoneOffsetMinutes = (args["endZoneOffsetMinutes"] as? Number)?.toInt()
        val start = Instant.parse(startIso)
        val end = Instant.parse(endIso)
        if (!start.isBefore(end)) {
            return null
        }
        val typeRaw = (args["workoutType"] as? String) ?: "strength"
        val exerciseType = when (typeRaw) {
            "running" -> ExerciseSessionRecord.EXERCISE_TYPE_RUNNING
            "walking" -> ExerciseSessionRecord.EXERCISE_TYPE_WALKING
            "cycling" -> ExerciseSessionRecord.EXERCISE_TYPE_BIKING
            "yoga" -> ExerciseSessionRecord.EXERCISE_TYPE_YOGA
            else -> ExerciseSessionRecord.EXERCISE_TYPE_STRENGTH_TRAINING
        }
        val segments = ((args["segments"] as? List<*>) ?: emptyList<Any>())
            .mapIndexed { index, rawSegment ->
                val segmentArgs = rawSegment as? Map<*, *>
                    ?: throw IllegalArgumentException(
                        "Invalid workout segment at index $index",
                    )
                buildWorkoutSegment(segmentArgs, start, end)
                    ?: throw IllegalArgumentException(
                        "Invalid workout segment at index $index",
                    )
            }
        var previousSegmentEnd: Instant? = null
        for (segment in segments) {
            val previousEnd = previousSegmentEnd
            if (previousEnd != null && segment.startTime.isBefore(previousEnd)) {
                throw IllegalArgumentException("Workout segments overlap")
            }
            previousSegmentEnd = segment.endTime
        }
        return ExerciseSessionRecord(
            startTime = start,
            startZoneOffset = toZoneOffset(startZoneOffsetMinutes),
            endTime = end,
            endZoneOffset = toZoneOffset(endZoneOffsetMinutes),
            metadata = exportMetadata(args),
            exerciseType = exerciseType,
            title = args["title"] as? String,
            notes = args["notes"] as? String,
            segments = segments,
        )
    }

    private fun buildWorkoutSegment(
        args: Map<*, *>,
        workoutStart: Instant,
        workoutEnd: Instant,
    ): ExerciseSegment? {
        val startIso = args["startUtcIso"] as? String ?: return null
        val endIso = args["endUtcIso"] as? String ?: return null
        val start = Instant.parse(startIso)
        val end = Instant.parse(endIso)
        if (!start.isBefore(end) || start.isBefore(workoutStart) || end.isAfter(workoutEnd)) {
            return null
        }
        val exerciseType = when (args["exerciseType"] as? String) {
            "weightlifting" -> ExerciseSegment.EXERCISE_SEGMENT_TYPE_WEIGHTLIFTING
            else -> return null
        }
        val repetitions = (args["repetitions"] as? Number)?.toInt() ?: return null
        if (repetitions < 0) return null
        val setIndex = (args["setIndex"] as? Number)?.toInt() ?: return null
        if (setIndex < 0) return null
        val weightKg = (args["weightKg"] as? Number)?.toDouble()
        val weight = weightKg?.takeIf { it.isFinite() && it >= 0.0 }
            ?.let(Mass::kilograms)
        return ExerciseSegment(
            startTime = start,
            endTime = end,
            segmentType = exerciseType,
            repetitions = repetitions,
            weight = weight,
            setIndex = setIndex,
            rateOfPerceivedExertion = null,
        )
    }

    private fun exportMetadata(args: Map<*, *>): Metadata {
        val clientRecordId = (args["externalId"] as? String)
            ?: (args["idempotencyKey"] as? String)
        val version = (args["exportRevision"] as? Number)?.toLong() ?: 0L
        return if (clientRecordId.isNullOrBlank()) Metadata.manualEntry() else {
            Metadata.manualEntry(
                clientRecordId = clientRecordId,
                clientRecordVersion = version,
            )
        }
    }

    private suspend fun insertRecordsWithQuotaBackoff(
        client: HealthConnectClient,
        records: List<Record>,
        operation: String,
    ) {
        val granted = client.permissionController.getGrantedPermissions()
        val required = records.mapNotNull(::writePermissionFor).toSet()
        if (!granted.containsAll(required)) {
            val missing = required - granted
            throw SecurityException(
                "Missing Health Connect write permission(s): ${missing.joinToString()}",
            )
        }
        var attempt = 0
        while (true) {
            try {
                client.insertRecords(records)
                return
            } catch (e: Exception) {
                val retryable = isQuotaExceededError(e)
                if (!retryable || attempt >= quotaRetryAttempts) {
                    throw e
                }
                attempt += 1
                val backoff = quotaRetryBackoffMs * attempt
                logExportDebug(
                    "Retrying $operation after quota error attempt=$attempt backoffMs=$backoff size=${records.size}",
                )
                delay(backoff)
            }
        }
    }

    private fun writePermissionFor(record: Record): String? = when (record) {
        is WeightRecord -> HealthPermission.getWritePermission(WeightRecord::class)
        is BodyFatRecord -> HealthPermission.getWritePermission(BodyFatRecord::class)
        is NutritionRecord -> HealthPermission.getWritePermission(NutritionRecord::class)
        is HydrationRecord -> HealthPermission.getWritePermission(HydrationRecord::class)
        is ExerciseSessionRecord -> HealthPermission.getWritePermission(ExerciseSessionRecord::class)
        else -> null
    }

    private fun isQuotaExceededError(error: Throwable): Boolean {
        var current: Throwable? = error
        while (current != null) {
            val candidate = current
            if (candidate.javaClass.name == "android.health.connect.HealthConnectException") {
                val code = runCatching {
                    candidate.javaClass.getMethod("getErrorCode").invoke(candidate) as? Int
                }.getOrNull()
                if (code == 7) return true // ERROR_RATE_LIMIT_EXCEEDED
            }
            current = current.cause
        }
        return false
    }

    private fun isPermissionError(error: Throwable): Boolean {
        var current: Throwable? = error
        while (current != null) {
            val candidate = current
            if (candidate is SecurityException) return true
            if (candidate.javaClass.name == "android.health.connect.HealthConnectException") {
                val code = runCatching {
                    candidate.javaClass.getMethod("getErrorCode").invoke(candidate) as? Int
                }.getOrNull()
                if (code == 5) return true // ERROR_SECURITY
            }
            current = current.cause
        }
        return false
    }

    private fun writeErrorCode(error: Throwable): String =
        if (isPermissionError(error)) "permission_denied" else "write_failed"

    private fun toZoneOffset(minutes: Int?): ZoneOffset {
        val safeMinutes = minutes ?: 0
        val clamped = safeMinutes.coerceIn(-18 * 60, 18 * 60)
        return ZoneOffset.ofTotalSeconds(clamped * 60)
    }

    private fun mapSleepStage(stage: Int): String {
        return when (stage) {
            SleepSessionRecord.STAGE_TYPE_AWAKE -> "awake"
            SleepSessionRecord.STAGE_TYPE_AWAKE_IN_BED -> "awake_in_bed"
            SleepSessionRecord.STAGE_TYPE_DEEP -> "deep"
            SleepSessionRecord.STAGE_TYPE_LIGHT -> "light"
            SleepSessionRecord.STAGE_TYPE_REM -> "rem"
            SleepSessionRecord.STAGE_TYPE_OUT_OF_BED -> "out_of_bed"
            else -> "asleep"
        }
    }

    private fun resolvePrimaryStepsSource(records: List<StepsRecord>): String? {
        if (records.isEmpty()) return null
        val recordsBySource = records.groupBy { it.metadata.dataOrigin.packageName }
        val prioritized =
            preferredStepsSources.firstOrNull { recordsBySource.containsKey(it) }
        if (prioritized != null) return prioritized
        return recordsBySource.maxByOrNull { entry ->
            entry.value.sumOf { it.count }
        }?.key
    }

    private fun consolidateStepRecords(
        records: List<StepsRecord>,
    ): List<StepsRecord> {
        if (records.isEmpty()) return records
        return records
            .groupBy {
                Triple(
                    it.startTime,
                    it.endTime,
                    it.metadata.dataOrigin.packageName,
                )
            }
            .mapNotNull { entry -> entry.value.maxByOrNull { it.count } }
            .sortedBy { it.startTime }
    }

    private fun handleReadSegments(call: MethodCall, result: MethodChannel.Result) {
        val status = HealthConnectClient.getSdkStatus(this)
        if (status != HealthConnectClient.SDK_AVAILABLE) {
            result.error("not_available", "Health Connect not available", null)
            return
        }

        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        val fromIso = args["fromUtcIso"] as? String
        val toIso = args["toUtcIso"] as? String
        if (fromIso == null || toIso == null) {
            result.success(emptyList<Map<String, Any?>>())
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            val hasPermission = hasPermissions(requiredPermissions)
            if (!hasPermission) {
                withContext(Dispatchers.Main) {
                    result.error("permission_denied", "Permissions not granted", null)
                }
                return@launch
            }

            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val from = Instant.parse(fromIso)
                val to = Instant.parse(toIso)
                val allRecords = mutableListOf<StepsRecord>()
                var pageToken: String? = null
                do {
                    val response = client.readRecords(
                        ReadRecordsRequest(
                            recordType = StepsRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(from, to),
                            pageToken = pageToken,
                        ),
                    )
                    allRecords.addAll(response.records)
                    pageToken = response.pageToken
                } while (pageToken != null)

                val primarySource = resolvePrimaryStepsSource(allRecords)
                val resolvedSource = primarySource?.takeIf { it.isNotBlank() }
                val filteredRecords = if (resolvedSource == null) {
                    allRecords
                } else {
                    allRecords.filter {
                        it.metadata.dataOrigin.packageName == resolvedSource
                    }
                }
                val payload = consolidateStepRecords(filteredRecords).map { record ->
                    mapOf(
                        "startAtUtcIso" to record.startTime.toString(),
                        "endAtUtcIso" to record.endTime.toString(),
                        "stepCount" to record.count.toInt(),
                        "sourceId" to record.metadata.dataOrigin.packageName,
                        "nativeId" to record.metadata.id,
                    )
                }
                withContext(Dispatchers.Main) {
                    result.success(payload)
                }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error("permission_denied", e.message, null)
                }
            }
        }
    }

    private fun handleReadHeartRateSamples(call: MethodCall, result: MethodChannel.Result) {
        val status = HealthConnectClient.getSdkStatus(this)
        if (status != HealthConnectClient.SDK_AVAILABLE) {
            result.error("not_available", "Health Connect not available", null)
            return
        }

        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        val fromIso = args["fromUtcIso"] as? String
        val toIso = args["toUtcIso"] as? String
        if (fromIso == null || toIso == null) {
            result.success(emptyList<Map<String, Any?>>())
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            val hasPermission = hasPermissions(setOf(heartRatePermission))
            if (!hasPermission) {
                withContext(Dispatchers.Main) {
                    result.error("permission_denied", "Permissions not granted", null)
                }
                return@launch
            }

            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val from = Instant.parse(fromIso)
                val to = Instant.parse(toIso)
                
                val payload = mutableListOf<Map<String, Any?>>()
                
                var pageToken: String? = null
                do {
                    val response = client.readRecords(
                        ReadRecordsRequest(
                            recordType = HeartRateRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(from, to),
                            pageSize = 2000,
                            pageToken = pageToken,
                        ),
                    )
                    
                    for (record in response.records) {
                        for ((index, sample) in record.samples.withIndex()) {
                            payload.add(mapOf(
                                "sampledAtUtcIso" to sample.time.toString(),
                                "bpm" to sample.beatsPerMinute.toDouble(),
                                "sourceId" to record.metadata.dataOrigin.packageName,
                                "nativeId" to "${record.metadata.id}-$index",
                            ))
                        }
                    }
                    
                    pageToken = response.pageToken
                } while (pageToken != null)

                payload.sortBy { row -> row["sampledAtUtcIso"] as String }
                
                withContext(Dispatchers.Main) {
                    result.success(payload)
                }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error("query_failed", e.message, null)
                }
            }
        }
    }

    private fun handleReadRestingHeartRateSamples(call: MethodCall, result: MethodChannel.Result) {
        if (HealthConnectClient.getSdkStatus(this) != HealthConnectClient.SDK_AVAILABLE) {
            result.error("not_available", "Health Connect not available", null)
            return
        }
        val fromIso = call.argument<String>("fromUtcIso")
        val toIso = call.argument<String>("toUtcIso")
        if (fromIso == null || toIso == null) {
            result.error("invalid_args", "Missing resting heart rate date range", null)
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            try {
                if (!hasPermissions(setOf(restingHeartRatePermission))) {
                    withContext(Dispatchers.Main) {
                        result.error("permission_denied", "Resting heart rate access not granted", null)
                    }
                    return@launch
                }
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val range = TimeRangeFilter.between(Instant.parse(fromIso), Instant.parse(toIso))
                val payload = mutableListOf<Map<String, Any>>()
                var pageToken: String? = null
                do {
                    val response = client.readRecords(
                        ReadRecordsRequest(
                            recordType = RestingHeartRateRecord::class,
                            timeRangeFilter = range,
                            pageToken = pageToken,
                        ),
                    )
                    for (record in response.records) {
                        payload.add(mapOf(
                            "sampledAtUtcIso" to record.time.toString(),
                            "bpm" to record.beatsPerMinute.toDouble(),
                            "sourceId" to record.metadata.dataOrigin.packageName,
                            "nativeId" to record.metadata.id,
                        ))
                    }
                    pageToken = response.pageToken
                } while (!pageToken.isNullOrEmpty())

                withContext(Dispatchers.Main) { result.success(payload) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) { result.error("query_failed", e.message, null) }
            }
        }
    }

    private suspend fun hasPermissions(requiredPermissions: Set<String>): Boolean {
        val status = HealthConnectClient.getSdkStatus(this)
        if (status != HealthConnectClient.SDK_AVAILABLE) return false
        val granted = HealthConnectClient.getOrCreate(this)
            .permissionController
            .getGrantedPermissions()
        return granted.containsAll(requiredPermissions)
    }

    private fun handlePickDirectory(result: MethodChannel.Result) {
        if (pendingDirectoryPickerResult != null) {
            result.error("busy", "Directory picker already active", null)
            return
        }
        pendingDirectoryPickerResult = result
        directoryPickerLauncher.launch(null)
    }

    /**
     * Copies a local file into the folder the user picked.
     *
     * Streamed from disk rather than handed the bytes over the channel: a
     * backup archive carries the meal previews and is far too big to be worth
     * copying through Dart.
     */
    private fun handleWriteFileToTree(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        val treeUriRaw = args["treeUri"] as? String
        val fileName = args["fileName"] as? String
        val sourcePath = args["sourcePath"] as? String
        val mimeType = (args["mimeType"] as? String) ?: "application/zip"

        if (treeUriRaw.isNullOrBlank() || fileName.isNullOrBlank() || sourcePath.isNullOrBlank()) {
            result.error("invalid_args", "treeUri, fileName and sourcePath are required", null)
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            try {
                val treeUri = Uri.parse(treeUriRaw)
                val root = DocumentFile.fromTreeUri(this@MainActivity, treeUri)
                    ?: throw IllegalStateException("Tree URI is not accessible")
                if (!root.canWrite()) {
                    throw IllegalStateException("Selected folder is not writable")
                }

                root.findFile(fileName)?.delete()
                val created = root.createFile(mimeType, fileName)
                    ?: throw IllegalStateException("Unable to create file in selected folder")

                val source = File(sourcePath)
                if (!source.isFile) {
                    throw IllegalStateException("Source file no longer exists")
                }
                contentResolver.openOutputStream(created.uri, "wt").use { out ->
                    if (out == null) {
                        throw IllegalStateException("Unable to open output stream")
                    }
                    source.inputStream().use { input -> input.copyTo(out) }
                    out.flush()
                }

                val displayPath = "${treeUriToDisplayPath(treeUri)}/$fileName"
                withContext(Dispatchers.Main) {
                    result.success(
                        mapOf(
                            "documentUri" to created.uri.toString(),
                            "displayPath" to displayPath,
                        ),
                    )
                }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error("write_failed", e.message, null)
                }
            }
        }
    }

    private fun handlePruneAutoBackupsInTree(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
        val treeUriRaw = args["treeUri"] as? String
        val filePrefix = (args["filePrefix"] as? String) ?: "train-libre-auto"
        val retention = (args["retention"] as? Int) ?: 7

        if (treeUriRaw.isNullOrBlank()) {
            result.error("invalid_args", "treeUri is required", null)
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            try {
                val treeUri = Uri.parse(treeUriRaw)
                val root = DocumentFile.fromTreeUri(this@MainActivity, treeUri)
                    ?: throw IllegalStateException("Tree URI is not accessible")

                val files = mutableListOf<DocumentFile>()
                for (file in root.listFiles()) {
                    if (file.isFile && (file.name?.startsWith(filePrefix) == true)) {
                        files.add(file)
                    }
                }
                files.sortByDescending { file: DocumentFile -> file.lastModified() }

                if (files.size > retention) {
                    for (index in retention until files.size) {
                        runCatching { files[index].delete() }
                    }
                }

                withContext(Dispatchers.Main) {
                    result.success(true)
                }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error("prune_failed", e.message, null)
                }
            }
        }
    }

    private fun treeUriToDisplayPath(uri: Uri): String {
        return try {
            val docId = DocumentsContract.getTreeDocumentId(uri)
            if (docId.startsWith("primary:")) {
                val relative = docId.removePrefix("primary:")
                if (relative.isBlank()) "/storage/emulated/0"
                else "/storage/emulated/0/$relative"
            } else {
                docId
            }
        } catch (_: Exception) {
            uri.toString()
        }
    }
}
