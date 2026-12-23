package com.family.son_allowance_app

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import java.io.File

/**
 * 카톡·Quick Share에서 zip을 'Lifecraft로 열기'(또는 공유) 했을 때 잠깐 켜지는 화면 없는 창구.
 * 파일을 앱 캐시에 복사하고, 아이콘을 누른 것과 똑같이 앱을 앞으로 부른다.
 * MainActivity가 직접 받으면 카톡 안에 앱이 하나 더 떠서 같은 DB를 둘이 열게 된다.
 * 내용 검사는 다트 쪽(SkinPackage)이 한다. 여기서는 크기만 막는다.
 */
class SkinOpenActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val dir = File(cacheDir, "skin_inbox").apply { mkdirs() }
        val part = File(dir, "incoming.part")
        try {
            // 다른 앱이 준 content 주소만 읽는다(file 주소로 우리 앱 안의 파일을 가리키지 못하게).
            val uri = source()?.takeIf { it.scheme == "content" } ?: error("no content uri")
            contentResolver.openInputStream(uri)!!.use { input ->
                part.outputStream().use { output ->
                    val buffer = ByteArray(64 * 1024)
                    var total = 0
                    while (true) {
                        val n = input.read(buffer)
                        if (n < 0) break
                        total += n
                        output.write(buffer, 0, n)
                        if (total > MAX_BYTES) break // 넘친 채로 두면 앱이 '너무 커요'라고 알린다
                    }
                }
            }
        } catch (e: Exception) {
            part.writeBytes(ByteArray(0)) // 빈 파일이면 앱이 '읽지 못했어요'라고 알린다
        }
        val target = File(dir, "incoming.zip")
        target.delete()
        part.renameTo(target)
        packageManager.getLaunchIntentForPackage(packageName)?.let { startActivity(it) }
        finish()
    }

    @Suppress("DEPRECATION")
    private fun source(): Uri? =
        if (intent.action == Intent.ACTION_SEND) intent.getParcelableExtra(Intent.EXTRA_STREAM)
        else intent.data

    private companion object {
        const val MAX_BYTES = 30 * 1024 * 1024
    }
}
