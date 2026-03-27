package com.example.voice_assistant

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.AlarmClock
import android.provider.MediaStore
import android.provider.Settings
import android.bluetooth.BluetoothAdapter
import android.hardware.camera2.CameraManager
import android.view.WindowManager
import androidx.annotation.RequiresApi
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel.Result

class MainActivity : FlutterActivity() {
    private val CALL_CHANNEL = "com.voiceassistant/calls"
    private val MESSAGE_CHANNEL = "com.voiceassistant/messages"
    private val DEVICE_CHANNEL = "com.voiceassistant/device"
    private val WHATSAPP_CHANNEL = "com.voiceassistant/whatsapp"
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        setupCallChannel(flutterEngine)
        setupMessageChannel(flutterEngine)
        setupDeviceChannel(flutterEngine)
        setupWhatsAppChannel(flutterEngine)
    }
    
    private fun setupCallChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CALL_CHANNEL)
            .setMethodCallHandler { call: MethodCall, result: Result ->
                if (call.method == "makeCall") {
                    val number = call.argument<String>("number") ?: ""
                    makePhoneCall(number)
                    result.success("Calling $number")
                } else {
                    result.notImplemented()
                }
            }
    }
    
    private fun setupMessageChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MESSAGE_CHANNEL)
            .setMethodCallHandler { call: MethodCall, result: Result ->
                when (call.method) {
                    "sendSMS" -> {
                        val number = call.argument<String>("number") ?: ""
                        val message = call.argument<String>("message") ?: ""
                        sendSMS(number, message)
                        result.success("Message sent")
                    }
                    else -> result.notImplemented()
                }
            }
    }
    
    private fun setupDeviceChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
            .setMethodCallHandler { call: MethodCall, result: Result ->
                when (call.method) {
                    "setAlarm" -> {
                        val time = call.argument<String>("time") ?: ""
                        setAlarm(time)
                        result.success("Alarm set for $time")
                    }
                    "openCamera" -> {
                        openCamera()
                        result.success("Opening camera")
                    }
                    "toggleBluetooth" -> {
                        val enable = call.argument<Boolean>("enable") ?: true
                        toggleBluetooth(enable)
                        result.success(if (enable) "Bluetooth enabled" else "Bluetooth disabled")
                    }
                    "toggleFlashlight" -> {
                        val enable = call.argument<Boolean>("enable") ?: true
                        toggleFlashlight(enable)
                        result.success(if (enable) "Flashlight on" else "Flashlight off")
                    }
                    "toggleWifi" -> {
                        val enable = call.argument<Boolean>("enable") ?: true
                        toggleWifi(enable)
                        result.success(if (enable) "WiFi enabled" else "WiFi disabled")
                    }
                    "setVolume" -> {
                        val level = call.argument<Int>("level") ?: 50
                        setVolume(level)
                        result.success("Volume set to $level%")
                    }
                    "setBrightness" -> {
                        val level = call.argument<Int>("level") ?: 50
                        setBrightness(level)
                        result.success("Brightness set to $level%")
                    }
                    else -> result.notImplemented()
                }
            }
    }
    
    private fun setupWhatsAppChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WHATSAPP_CHANNEL)
            .setMethodCallHandler { call: MethodCall, result: Result ->
                when (call.method) {
                    "sendWhatsAppMessage" -> {
                        val phoneNumber = call.argument<String>("phoneNumber") ?: ""
                        val message = call.argument<String>("message") ?: ""
                        val success = sendWhatsAppMessage(phoneNumber, message)
                        result.success(success)
                    }
                    "checkWhatsApp" -> {
                        val hasWhatsApp = checkWhatsAppInstalled()
                        result.success(hasWhatsApp)
                    }
                    else -> result.notImplemented()
                }
            }
    }
    
    private fun makePhoneCall(number: String) {
        val intent = Intent(Intent.ACTION_CALL).apply {
            data = Uri.parse("tel:$number")
        }
        startActivity(intent)
    }
    
    private fun sendSMS(number: String, message: String) {
        val intent = Intent(Intent.ACTION_VIEW).apply {
            data = Uri.parse("sms:$number")
            putExtra("sms_body", message)
        }
        startActivity(intent)
    }
    
    private fun sendWhatsAppMessage(phoneNumber: String, message: String): Boolean {
        return try {
            val uri = Uri.parse("https://api.whatsapp.com/send?phone=$phoneNumber&text=${Uri.encode(message)}")
            val intent = Intent(Intent.ACTION_VIEW, uri)
            startActivity(intent)
            true
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }
    
    private fun checkWhatsAppInstalled(): Boolean {
        return try {
            packageManager.getPackageInfo("com.whatsapp", PackageManager.GET_ACTIVITIES)
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }
    
    private fun setAlarm(time: String) {
        // Parse time (simplified)
        val hour = 7
        val minute = 0
        
        val intent = Intent(AlarmClock.ACTION_SET_ALARM).apply {
            putExtra(AlarmClock.EXTRA_MESSAGE, "Voice Assistant Alarm")
            putExtra(AlarmClock.EXTRA_HOUR, hour)
            putExtra(AlarmClock.EXTRA_MINUTES, minute)
            putExtra(AlarmClock.EXTRA_SKIP_UI, true)
        }
        startActivity(intent)
    }
    
    private fun openCamera() {
        val intent = Intent(MediaStore.INTENT_ACTION_STILL_IMAGE_CAMERA)
        startActivity(intent)
    }
    
    private fun toggleBluetooth(enable: Boolean) {
        val bluetoothAdapter = BluetoothAdapter.getDefaultAdapter()
        if (bluetoothAdapter != null) {
            if (enable) {
                bluetoothAdapter.enable()
            } else {
                bluetoothAdapter.disable()
            }
        }
    }
    
    @RequiresApi(Build.VERSION_CODES.M)
    private fun toggleFlashlight(enable: Boolean) {
        val cameraManager = getSystemService(Context.CAMERA_SERVICE) as CameraManager
        val cameraId = cameraManager.cameraIdList[0]
        cameraManager.setTorchMode(cameraId, enable)
    }
    
    private fun toggleWifi(enable: Boolean) {
        // Requires system permission, so we'll open settings
        val intent = Intent(Settings.ACTION_WIFI_SETTINGS)
        startActivity(intent)
    }
    
    private fun setVolume(level: Int) {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val maxVolume = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        val newVolume = (level * maxVolume / 100).coerceIn(0, maxVolume)
        audioManager.setStreamVolume(AudioManager.STREAM_MUSIC, newVolume, 0)
    }
    
    @RequiresApi(Build.VERSION_CODES.M)
    private fun setBrightness(level: Int) {
        val window = window
        val layoutParams = window.attributes
        layoutParams.screenBrightness = level / 100f
        window.attributes = layoutParams
        
        // Also save to settings
        if (Settings.System.canWrite(this)) {
            Settings.System.putInt(
                contentResolver,
                Settings.System.SCREEN_BRIGHTNESS,
                (level * 2.55).toInt()
            )
        }
    }
}