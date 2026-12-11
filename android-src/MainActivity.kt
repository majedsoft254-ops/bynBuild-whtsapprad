package com.raddad.raddad

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channel = "app.raddad/control"
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel).setMethodCallHandler { call, result ->
            val prefs = getSharedPreferences("raddad", MODE_PRIVATE)
            when (call.method) {
                "getConfig" -> result.success(mapOf("enabled" to prefs.getBoolean("enabled", false), "sms" to prefs.getBoolean("sms", true), "whatsapp" to prefs.getBoolean("whatsapp", true), "saveUnknown" to prefs.getBoolean("saveUnknown", false), "mode" to prefs.getString("mode", "جاهز"), "reply" to prefs.getString("reply", "مرحباً! وصلتني رسالتك، سأرد عليك في أقرب وقت."), "ignored" to prefs.getString("ignored", "")))
                "saveConfig" -> {
                    val map = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                    prefs.edit().putBoolean("enabled", map["enabled"] as? Boolean ?: false).putBoolean("sms", map["sms"] as? Boolean ?: true).putBoolean("whatsapp", map["whatsapp"] as? Boolean ?: true).putBoolean("saveUnknown", map["saveUnknown"] as? Boolean ?: false).putString("mode", map["mode"] as? String ?: "جاهز").putString("reply", map["reply"] as? String ?: "").putString("ignored", map["ignored"] as? String ?: "").apply()
                    result.success(true)
                }
                "requestSmsPermissions" -> {
                    val permissions = arrayOf(Manifest.permission.RECEIVE_SMS, Manifest.permission.SEND_SMS)
                    ActivityCompat.requestPermissions(this, permissions, 401)
                    result.success(true)
                }
                "requestContactsPermission" -> {
                    ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.READ_CONTACTS, Manifest.permission.WRITE_CONTACTS), 402)
                    result.success(true)
                }
                "openNotificationSettings" -> { startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)); result.success(true) }
                else -> result.notImplemented()
            }
        }
    }
}
