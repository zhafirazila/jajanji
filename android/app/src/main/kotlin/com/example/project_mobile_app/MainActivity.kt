package com.example.project_mobile_app

import android.os.Build
import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var waktu = -1
    private fun aktifkan(m: Int, result: MethodChannel.Result) {
        try {
            if (PengingatReceiver.boleh(this)) {
                PengingatReceiver.jadwal(this, m)
                result.success(m)
            } else result.success(-2)
        } catch (e: Exception) { result.error("jadwal", e.message, null) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "jajanji/pengingat")
            .setMethodCallHandler { call, result ->
                val prefs = PengingatReceiver.prefs(this)
                when (call.method) {
                    "baca" -> {
                        val m = prefs.getInt("menit", -1)
                        if (m >= 0 && !PengingatReceiver.boleh(this)) {
                            PengingatReceiver.jadwal(this, -1)
                            result.success(-2)
                        } else result.success(m)
                    }
                    "tawar" -> {
                        val baru = !prefs.getBoolean("ditawari", false)
                        prefs.edit().putBoolean("ditawari", true).apply()
                        result.success(baru)
                    }
                    "ubah" -> {
                        val m = call.arguments as Int
                        if (m == -1) {
                            PengingatReceiver.jadwal(this, -1)
                            result.success(-1)
                        } else if (Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission("android.permission.POST_NOTIFICATIONS") != 0) {
                            if (pending != null) result.error("busy", "Menunggu izin", null)
                            else {
                                waktu = m
                                pending = result
                                requestPermissions(arrayOf("android.permission.POST_NOTIFICATIONS"), 701)
                            }
                        } else aktifkan(m, result)
                    }
                    "izin" -> {
                        startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            android.net.Uri.parse("package:" + packageName)))
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 701) {
            val r = pending ?: return
            pending = null
            if (grantResults.firstOrNull() == 0) aktifkan(waktu, r) else r.success(-2)
        }
    }
}
