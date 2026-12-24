package com.family.son_allowance_app

import android.content.ContentValues
import android.content.Context
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import kotlin.concurrent.thread

/** 스티커 그림을 갤러리(Pictures/Lifecraft)에 저장한다. 안드로이드 10부터는 권한이 필요 없다. */
object Gallery {
    fun attach(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        MethodChannel(messenger, "lifecraft/gallery").setMethodCallHandler { call, result ->
            if (call.method != "save") return@setMethodCallHandler result.notImplemented()
            val png = call.argument<ByteArray>("png")
            val name = call.argument<String>("name")
            if (png == null || name == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                return@setMethodCallHandler result.error("gallery", "unsupported", null)
            }
            val main = Handler(Looper.getMainLooper())
            thread {
                try {
                    save(app, png, name)
                    main.post { result.success(null) }
                } catch (e: Exception) {
                    main.post { result.error("gallery", e.message, null) }
                }
            }
        }
    }

    private fun save(context: Context, png: ByteArray, name: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, "$name.png")
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/Lifecraft")
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
            ?: throw IOException("insert")
        try {
            (resolver.openOutputStream(uri) ?: throw IOException("open")).use { it.write(png) }
            values.clear()
            values.put(MediaStore.Images.Media.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }
}
