package com.example.imei_getter

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry

/** ImeiGetterPlugin */
class ImeiGetterPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private var context: Context? = null
    private var activity: android.app.Activity? = null
    private var permissionResultHandler: PluginRegistry.RequestPermissionsResultListener? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "imei_getter")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        setupPermissionResultHandler(binding)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        setupPermissionResultHandler(binding)
    }

    override fun onDetachedFromActivity() {
        activity = null
        permissionResultHandler = null
    }

    private fun setupPermissionResultHandler(binding: ActivityPluginBinding) {
        permissionResultHandler = PluginRegistry.RequestPermissionsResultListener { requestCode, permissions, grantResults ->
            if (requestCode == PERMISSION_REQUEST_CODE) {
                // Permission result is handled asynchronously via the pending result
                true
            } else {
                false
            }
        }
        binding.addRequestPermissionsResultListener(permissionResultHandler!!)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getDeviceIdentifier" -> {
                try {
                    val identifier = getDeviceIdentifier()
                    result.success(identifier)
                } catch (e: Exception) {
                    result.error("ERROR", "Failed to get device identifier: ${e.message}", null)
                }
            }
            "hasPermission" -> {
                val hasPermission = hasPermission()
                result.success(hasPermission)
            }
            "requestPermission" -> {
                requestPermission(result)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    @SuppressLint("HardwareIds")
    private fun getDeviceIdentifier(): Map<String, String>? {
        val ctx = context ?: return null

        // Android 10 (API 29) and above: IMEI is restricted, use ANDROID_ID
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val androidId = Settings.Secure.getString(ctx.contentResolver, Settings.Secure.ANDROID_ID)
            return mapOf("id" to androidId, "type" to "ANDROID_ID")
        }

        // Android 9 and below: Try to get IMEI if permission is granted
        if (hasPermission()) {
            if (ctx.packageManager.hasSystemFeature(PackageManager.FEATURE_TELEPHONY)) {
                try {
                    val telephonyManager = ctx.getSystemService(Context.TELEPHONY_SERVICE) as android.telephony.TelephonyManager
                    val imei = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        telephonyManager.imei
                    } else {
                        @Suppress("DEPRECATION")
                        telephonyManager.deviceId
                    }
                    if (!imei.isNullOrBlank()) {
                        return mapOf("id" to imei, "type" to "IMEI")
                    }
                } catch (e: SecurityException) {
                    // Permission not granted, fall through to ANDROID_ID
                } catch (e: Exception) {
                    // Other error, fall through to ANDROID_ID
                }
            }
        }

        // Fallback to ANDROID_ID
        val androidId = Settings.Secure.getString(ctx.contentResolver, Settings.Secure.ANDROID_ID)
        return mapOf("id" to androidId, "type" to "ANDROID_ID")
    }

    private fun hasPermission(): Boolean {
        val ctx = context ?: return false

        // Android 10+ doesn't need permission for ANDROID_ID
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            return true
        }

        // Check READ_PHONE_STATE permission
        return ContextCompat.checkSelfPermission(
            ctx,
            Manifest.permission.READ_PHONE_STATE
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun requestPermission(result: Result) {
        val act = activity
        val ctx = context

        if (act == null || ctx == null) {
            result.error("ERROR", "Activity or context is null", null)
            return
        }

        // Android 10+ doesn't need permission for ANDROID_ID
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            result.success(null)
            return
        }

        // Check if already granted
        if (hasPermission()) {
            result.success(null)
            return
        }

        // Request permission
        ActivityCompat.requestPermissions(
            act,
            arrayOf(Manifest.permission.READ_PHONE_STATE),
            PERMISSION_REQUEST_CODE
        )

        // Note: We can't wait for the result here synchronously.
        // The permission result will be handled by the system.
        // The caller should check hasPermission() after calling this.
        result.success(null)
    }

    companion object {
        private const val PERMISSION_REQUEST_CODE = 1001
    }
}


