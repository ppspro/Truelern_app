package com.truelern.app

import android.Manifest
import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    companion object {
        private const val PERMISSION_REQUEST_CODE = 4401
        private const val DEVICE_CREDENTIAL_REQUEST_CODE = 4402
        private const val CHANNEL = "com.truelern.app/camera_controls"
        private const val DEVICE_AUTH_CHANNEL = "com.truelern.app/device_auth"
        private const val VIEW_TYPE = "com.truelern.app/camera_preview"
        private const val PREFS_NAME = "truelern_permission_prefs"
        private const val KEY_ASKED_CAMERA = "asked_camera"
        private const val KEY_ASKED_MIC = "asked_mic"
    }

    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingDeviceAuthResult: MethodChannel.Result? = null

    private fun permissionPrefs() = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    private fun isDeviceSecureCompat(): Boolean {
        val keyguardManager = getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
            ?: return false
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            keyguardManager.isDeviceSecure
        } else {
            @Suppress("DEPRECATION")
            keyguardManager.isKeyguardSecure
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        flutterEngine.platformViewsController.registry.registerViewFactory(
            VIEW_TYPE,
            CameraPlatformViewFactory(this)
        )

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_AUTH_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isDeviceSecure" -> {
                    result.success(isDeviceSecureCompat())
                }
                "authenticateDeviceCredential" -> {
                    if (pendingDeviceAuthResult != null) {
                        result.success(
                            mapOf(
                                "status" to "error",
                                "message" to "Another security prompt is already active."
                            )
                        )
                        return@setMethodCallHandler
                    }
                    val keyguardManager = getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
                    if (keyguardManager == null || !isDeviceSecureCompat()) {
                        result.success(
                            mapOf(
                                "status" to "noScreenLock",
                                "message" to "No screen lock (PIN, pattern, password, or biometric) is set on this device."
                            )
                        )
                        return@setMethodCallHandler
                    }

                    val title = call.argument<String>("title") ?: "Unlock TrueLern"
                    val subtitle = call.argument<String>("subtitle")
                        ?: "Confirm your device PIN, pattern, or password"

                    try {
                        @Suppress("DEPRECATION")
                        val intent = keyguardManager.createConfirmDeviceCredentialIntent(title, subtitle)
                        if (intent == null) {
                            result.success(
                                mapOf(
                                    "status" to "noScreenLock",
                                    "message" to "No screen lock is configured on this device."
                                )
                            )
                            return@setMethodCallHandler
                        }
                        pendingDeviceAuthResult = result
                        @Suppress("DEPRECATION")
                        startActivityForResult(intent, DEVICE_CREDENTIAL_REQUEST_CODE)
                    } catch (e: Exception) {
                        pendingDeviceAuthResult = null
                        result.success(
                            mapOf(
                                "status" to "error",
                                "message" to (e.localizedMessage ?: "Unable to launch device lock verification.")
                            )
                        )
                    }
                }
                "openSecuritySettings" -> {
                    try {
                        val securityIntent = Intent(Settings.ACTION_SECURITY_SETTINGS).apply {
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        startActivity(securityIntent)
                        result.success(true)
                    } catch (_: Exception) {
                        try {
                            val fallbackIntent = Intent(Settings.ACTION_SETTINGS).apply {
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(fallbackIntent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SECURITY_SETTINGS_ERROR", e.localizedMessage, null)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "checkPermissions" -> {
                    val prefs = permissionPrefs()
                    val cameraGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED
                    val micGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
                    val cameraAsked = prefs.getBoolean(KEY_ASKED_CAMERA, false)
                    val micAsked = prefs.getBoolean(KEY_ASKED_MIC, false)
                    val cameraPermanentlyDenied = !cameraGranted && cameraAsked && !ActivityCompat.shouldShowRequestPermissionRationale(this, Manifest.permission.CAMERA)
                    val micPermanentlyDenied = !micGranted && micAsked && !ActivityCompat.shouldShowRequestPermissionRationale(this, Manifest.permission.RECORD_AUDIO)

                    result.success(mapOf(
                        "camera" to cameraGranted,
                        "microphone" to micGranted,
                        "cameraPermanentlyDenied" to cameraPermanentlyDenied,
                        "microphonePermanentlyDenied" to micPermanentlyDenied
                    ))
                }
                "requestPermissions" -> {
                    val cameraGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED
                    val micGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED

                    if (cameraGranted && micGranted) {
                        result.success(mapOf(
                            "camera" to true,
                            "microphone" to true,
                            "cameraPermanentlyDenied" to false,
                            "microphonePermanentlyDenied" to false
                        ))
                        return@setMethodCallHandler
                    }

                    permissionPrefs().edit()
                        .putBoolean(KEY_ASKED_CAMERA, true)
                        .putBoolean(KEY_ASKED_MIC, true)
                        .apply()

                    pendingPermissionResult = result
                    ActivityCompat.requestPermissions(
                        this,
                        arrayOf(Manifest.permission.CAMERA, Manifest.permission.RECORD_AUDIO),
                        PERMISSION_REQUEST_CODE
                    )
                }
                "openAppSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                            data = Uri.fromParts("package", packageName, null)
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("APP_SETTINGS_ERROR", e.localizedMessage, null)
                    }
                }
                "startCamera" -> {
                    CameraPlatformView.activeInstance?.startCamera()
                    result.success(true)
                }
                "stopCamera" -> {
                    CameraPlatformView.activeInstance?.stopCamera()
                    result.success(true)
                }
                "isFrontCameraAvailable" -> {
                    val available = CameraPlatformView.isFrontCameraAvailable(this)
                    result.success(available)
                }
                else -> result.notImplemented()
            }
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == DEVICE_CREDENTIAL_REQUEST_CODE) {
            val callback = pendingDeviceAuthResult
            pendingDeviceAuthResult = null
            if (callback != null) {
                when (resultCode) {
                    Activity.RESULT_OK -> callback.success(
                        mapOf("status" to "authenticated")
                    )
                    Activity.RESULT_CANCELED -> callback.success(
                        mapOf(
                            "status" to "cancelled",
                            "message" to "Verification was cancelled."
                        )
                    )
                    else -> callback.success(
                        mapOf(
                            "status" to "error",
                            "message" to "Device lock verification failed."
                        )
                    )
                }
            }
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == PERMISSION_REQUEST_CODE) {
            val cameraGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED
            val micGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
            val cameraPermanentlyDenied = !cameraGranted && !ActivityCompat.shouldShowRequestPermissionRationale(this, Manifest.permission.CAMERA)
            val micPermanentlyDenied = !micGranted && !ActivityCompat.shouldShowRequestPermissionRationale(this, Manifest.permission.RECORD_AUDIO)

            pendingPermissionResult?.success(mapOf(
                "camera" to cameraGranted,
                "microphone" to micGranted,
                "cameraPermanentlyDenied" to cameraPermanentlyDenied,
                "microphonePermanentlyDenied" to micPermanentlyDenied
            ))
            pendingPermissionResult = null
        }
    }
}
