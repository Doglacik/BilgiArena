package com.bilgiarena.app

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private val channel = "com.bilgiarena.app/backup"
    private val writeRequest = 8101
    private val readRequest = 8102
    private var pending: MethodChannel.Result? = null
    private var exportText: String? = null
    private val maxBytes = 1024 * 1024

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                if (call.method != "exportBackup" && call.method != "pickBackup") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pending != null) {
                    result.error("BUSY", "Başka bir dosya işlemi sürüyor.", null)
                    return@setMethodCallHandler
                }
                try {
                    if (call.method == "exportBackup") {
                        val text = call.argument<String>("json")
                        val name = call.argument<String>("name") ?: "BilgiArena-yedek.json"
                        if (text == null || text.toByteArray(Charsets.UTF_8).size > maxBytes) {
                            result.error("INVALID", "Yedek verisi geçersiz.", null)
                            return@setMethodCallHandler
                        }
                        pending = result
                        exportText = text
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(Intent.EXTRA_TITLE, name)
                        }
                        startActivityForResult(intent, writeRequest)
                    } else {
                        pending = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/json","text/plain","application/octet-stream"))
                        }
                        startActivityForResult(intent, readRequest)
                    }
                } catch (e: Exception) {
                    pending = null
                    exportText = null
                    result.error("PICKER_FAILED", e.message, null)
                }
            }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != writeRequest && requestCode != readRequest) return
        val callback = pending ?: return
        pending = null
        val text = exportText
        exportText = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.success(null)
            return
        }
        try {
            if (requestCode == writeRequest) {
                val payload = text ?: throw IllegalStateException("Yedek verisi bulunamadı.")
                contentResolver.openOutputStream(uri, "wt")?.use {
                    it.write(payload.toByteArray(Charsets.UTF_8))
                    it.flush()
                } ?: throw IllegalStateException("Dosya açılamadı.")
                callback.success(true)
            } else {
                val bytes = contentResolver.openInputStream(uri)?.use { input ->
                    val buffer = ByteArray(8192)
                    val output = ByteArrayOutputStream()
                    var read = input.read(buffer)
                    while (read != -1) {
                        if (output.size() + read > maxBytes) throw IllegalArgumentException("Yedek dosyası çok büyük.")
                        output.write(buffer, 0, read)
                        read = input.read(buffer)
                    }
                    output.toByteArray()
                } ?: throw IllegalStateException("Dosya okunamadı.")
                callback.success(bytes.toString(Charsets.UTF_8))
            }
        } catch (e: Exception) {
            callback.error("FILE_ERROR", e.message, null)
        }
    }
}
