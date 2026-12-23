package com.family.son_allowance_app

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

/**
 * 앱이 내려받은 새 APK로 자기 자신을 업데이트한다(다트 쪽은 lib/services/update_service.dart).
 * 같은 앱, 더 높은 버전, 같은 서명일 때만 안드로이드에 설치를 맡긴다.
 * 안드로이드 12부터는 자기 자신을 업데이트할 때 확인 창이 생략될 수 있고, 필요하면 안드로이드가 창을 띄운다.
 */
object AppUpdater {
    private var channel: MethodChannel? = null

    fun attach(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        channel = MethodChannel(messenger, "lifecraft/update").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "canInstall" -> result.success(
                        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
                            app.packageManager.canRequestPackageInstalls()
                    )
                    "openSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            context.startActivity(
                                Intent(
                                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                    Uri.parse("package:${app.packageName}")
                                )
                            )
                        }
                        result.success(null)
                    }
                    "install" -> {
                        val apk = File(call.arguments as String)
                        val main = Handler(Looper.getMainLooper())
                        thread {
                            try {
                                install(app, apk)
                                main.post { result.success(null) }
                            } catch (e: Exception) {
                                main.post { result.error("install", e.message, null) }
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    fun failed(status: Int) {
        channel?.invokeMethod("failed", status)
    }

    private fun install(context: Context, apk: File) {
        check(isOurUpdate(context.packageManager, context.packageName, apk)) { "not our app" }
        val installer = context.packageManager.packageInstaller
        // 전에 하다 만 설치가 자리를 차지하지 않게 치운다.
        installer.mySessions.forEach {
            try {
                installer.abandonSession(it.sessionId)
            } catch (_: Exception) {
            }
        }
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
        params.setAppPackageName(context.packageName)
        params.setSize(apk.length())
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            params.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
        }
        val id = installer.createSession(params)
        try {
            installer.openSession(id).use { session ->
                session.openWrite("app.apk", 0, apk.length()).use { out ->
                    apk.inputStream().use { it.copyTo(out, 256 * 1024) }
                    session.fsync(out)
                }
                val intent = Intent(context, UpdateResultReceiver::class.java)
                // 안드로이드가 결과를 채워 넣어야 해서 MUTABLE. 받는 곳은 우리 앱으로 고정돼 있다.
                val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
                session.commit(PendingIntent.getBroadcast(context, id, intent, flags).intentSender)
            }
        } catch (e: Exception) {
            installer.abandonSession(id)
            throw e
        }
    }

    private fun isOurUpdate(pm: PackageManager, name: String, apk: File): Boolean {
        val signed = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P
        val flags = if (signed) PackageManager.GET_SIGNING_CERTIFICATES else 0
        val next = pm.getPackageArchiveInfo(apk.path, flags) ?: return false
        val now = pm.getPackageInfo(name, flags)
        if (next.packageName != name || code(next) <= code(now)) return false
        // 더 낮은 안드로이드에서는 설치할 때 시스템이 서명을 견준다.
        return !signed || signers(next).let { it.isNotEmpty() && it == signers(now) }
    }

    @Suppress("DEPRECATION")
    private fun code(info: PackageInfo): Long =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode
        else info.versionCode.toLong()

    private fun signers(info: PackageInfo): Set<String> =
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) emptySet()
        else info.signingInfo?.apkContentsSigners?.map { it.toCharsString() }?.toSet() ?: emptySet()
}

/** 설치 결과를 받는다. 확인이 필요하면 안드로이드의 설치 창을 띄운다. */
class UpdateResultReceiver : BroadcastReceiver() {
    @Suppress("DEPRECATION")
    override fun onReceive(context: Context, intent: Intent) {
        val status =
            intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
        when (status) {
            PackageInstaller.STATUS_SUCCESS -> Unit
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                val confirm = intent.getParcelableExtra<Intent>(Intent.EXTRA_INTENT)
                if (confirm == null) AppUpdater.failed(status)
                else context.startActivity(confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            }
            else -> AppUpdater.failed(status)
        }
    }
}
