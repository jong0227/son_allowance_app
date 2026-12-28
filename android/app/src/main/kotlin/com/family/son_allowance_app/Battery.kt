package com.family.son_allowance_app

import android.annotation.SuppressLint
import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.PowerManager
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** 앱을 닫아 두어도 가족 소식을 확인하도록, 배터리 아끼기에서 빼 달라고 묻는다. */
object Battery {
    @SuppressLint("BatteryLife") // 스토어에 올리지 않는 가족용 앱
    fun attach(activity: Activity, messenger: BinaryMessenger) {
        MethodChannel(messenger, "lifecraft/battery").setMethodCallHandler { call, result ->
            when (call.method) {
                "free" -> result.success(
                    activity.getSystemService(PowerManager::class.java)
                        .isIgnoringBatteryOptimizations(activity.packageName)
                )
                "ask" -> try {
                    activity.startActivity(
                        Intent(
                            Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                            Uri.parse("package:${activity.packageName}")
                        )
                    )
                    result.success(null)
                } catch (e: Exception) {
                    result.error("battery", e.message, null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
