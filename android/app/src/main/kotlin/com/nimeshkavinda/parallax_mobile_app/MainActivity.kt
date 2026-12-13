package com.nimeshkavinda.parallax_mobile_app

import android.Manifest.permission.WRITE_EXTERNAL_STORAGE
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import android.provider.MediaStore.MediaColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

private const val XLSX = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
private const val WRITE_REQUEST = 701

/** Hosts the Flutter app, saves exports to Downloads and opens notification settings. */
class MainActivity : FlutterActivity() {
    private var pendingWrite: ((Boolean) -> Unit)? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "parallax/maps")
            .setMethodCallHandler { call, result ->
                if (call.method == "hasKey") result.success(BuildConfig.HAS_MAPS_KEY)
                else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "orders/downloads")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "save" -> {
                        val name = call.argument<String>("name")
                        val bytes = call.argument<ByteArray>("bytes")
                        if (name == null || !name.matches(Regex("[a-z0-9-]+-orders\\.xlsx")) ||
                            bytes == null || bytes.isEmpty() || pendingWrite != null
                        ) {
                            result.error("storage", null, null)
                            return@setMethodCallHandler
                        }
                        val write = { granted: Boolean ->
                            if (granted) {
                                thread {
                                    try {
                                        result.success(save(name, bytes))
                                    } catch (_: Exception) {
                                        result.error("storage", null, null)
                                    }
                                }
                            } else {
                                result.error("storage", null, null)
                            }
                            Unit
                        }
                        if (Build.VERSION.SDK_INT < 29 &&
                            checkSelfPermission(WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED
                        ) {
                            pendingWrite = write
                            requestPermissions(arrayOf(WRITE_EXTERNAL_STORAGE), WRITE_REQUEST)
                        } else {
                            write(true)
                        }
                    }
                    "open" -> {
                        try {
                            val uri = Uri.parse(call.arguments as String)
                            require(uri.scheme == "content" && uri.authority == MediaStore.AUTHORITY)
                            startActivity(Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(uri, XLSX)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            })
                            result.success(null)
                        } catch (_: Exception) {
                            result.error("viewer", null, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "parallax/notification_settings")
            .setMethodCallHandler { call, result ->
                if (call.method == "open") {
                    startActivity(notificationSettingsIntent())
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    // Android 8 added a screen for an app's notifications; older versions
    // only have the app details screen.
    private fun notificationSettingsIntent(): Intent =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", packageName, null))
        }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, grants: IntArray) {
        if (code == WRITE_REQUEST) {
            val write = pendingWrite
            pendingWrite = null
            write?.invoke(grants.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        } else {
            super.onRequestPermissionsResult(code, permissions, grants)
        }
    }

    @Suppress("DEPRECATION")
    private fun save(name: String, bytes: ByteArray): Map<String, String> {
        val values = ContentValues().apply {
            put(MediaColumns.DISPLAY_NAME, name)
            put(MediaColumns.MIME_TYPE, XLSX)
        }
        if (Build.VERSION.SDK_INT < 29) {
            val directory = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
            check(directory.isDirectory || directory.mkdirs())
            var file = File(directory, name)
            var index = 1
            while (!file.createNewFile()) {
                file = File(directory, "${name.removeSuffix(".xlsx")} (${index++}).xlsx")
            }
            try {
                file.writeBytes(bytes)
                values.put(MediaColumns.DATA, file.absolutePath)
                values.put(MediaColumns.DISPLAY_NAME, file.name)
                val uri = checkNotNull(contentResolver.insert(MediaStore.Files.getContentUri("external"), values))
                return mapOf("uri" to uri.toString(), "name" to file.name)
            } catch (error: Exception) {
                file.delete()
                throw error
            }
        }

        values.put(MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
        values.put(MediaColumns.IS_PENDING, 1)
        val uri = checkNotNull(contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values))
        try {
            checkNotNull(contentResolver.openOutputStream(uri)).use { it.write(bytes) }
            val publish = ContentValues().apply { put(MediaColumns.IS_PENDING, 0) }
            check(contentResolver.update(uri, publish, null, null) == 1)
            // Downloads may add a suffix when the merchant exports twice.
            val actualName = checkNotNull(contentResolver.query(
                uri, arrayOf(MediaColumns.DISPLAY_NAME), null, null, null
            )).use {
                check(it.moveToFirst())
                it.getString(0)
            }
            return mapOf("uri" to uri.toString(), "name" to actualName)
        } catch (error: Exception) {
            contentResolver.delete(uri, null, null)
            throw error
        }
    }
}
