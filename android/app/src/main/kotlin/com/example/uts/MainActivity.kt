package com.example.uts

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val preferences by lazy { getSharedPreferences("alur_malam", MODE_PRIVATE) }
    private var pendingPhoto: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "alur_malam/profile")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "load" -> result.success(mapOf(
                        "name" to preferences.getString("name", "ADMIN"),
                        "photo" to preferences.getString("photo", null),
                        "loggedIn" to preferences.getBoolean("loggedIn", false),
                        "selected" to (preferences.getStringSet("selected", emptySet())?.toList() ?: emptyList<String>())
                    ))
                    "save" -> {
                        val saved = preferences.edit()
                            .putString("name", call.argument<String>("name"))
                            .putBoolean("loggedIn", call.argument<Boolean>("loggedIn") ?: false)
                            .putStringSet("selected", call.argument<List<String>>("selected")?.toSet() ?: emptySet())
                            .commit()
                        if (saved) result.success(null) else result.error("save_failed", "Cannot save profile", null)
                    }
                    "pickPhoto" -> {
                        if (pendingPhoto != null) {
                            result.error("busy", "Photo picker already open", null)
                        } else {
                            pendingPhoto = result
                            try {
                                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                    type = "image/*"
                                    addCategory(Intent.CATEGORY_OPENABLE)
                                }
                                startActivityForResult(intent, 401)
                            } catch (e: Exception) {
                                pendingPhoto = null
                                result.error("picker_failed", e.message, null)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Uses the Android document picker callback")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != 401) return
        val result = pendingPhoto ?: return
        pendingPhoto = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        try {
            val file = File(filesDir, "profile_${System.currentTimeMillis()}.img")
            contentResolver.openInputStream(uri)?.use { input ->
                file.outputStream().use { output -> input.copyTo(output) }
            } ?: throw IllegalStateException("Cannot open photo")
            val oldPath = preferences.getString("photo", null)
            if (!preferences.edit().putString("photo", file.absolutePath).commit()) {
                file.delete()
                throw IllegalStateException("Cannot save photo")
            }
            oldPath?.let { old ->
                val previous = File(old)
                if (previous.parentFile == filesDir && previous.name.startsWith("profile_")) previous.delete()
            }
            result.success(file.absolutePath)
        } catch (e: Exception) {
            result.error("photo_failed", e.message, null)
        }
    }
}
