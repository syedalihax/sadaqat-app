package com.example.sadaqat_app

import android.util.AtomicFile
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.concurrent.Executors
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject

class MainActivity : FlutterActivity() {
    private val queueExecutor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val queueFile = AtomicFile(File(filesDir, "pending_entries.json"))
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.sadaqat_app/pending_queue",
        ).setMethodCallHandler { call, result ->
            if (call.method !in setOf("load", "add", "remove")) {
                result.notImplemented()
                return@setMethodCallHandler
            }

            queueExecutor.execute {
                try {
                    val response = when (call.method) {
                        "load" -> readQueue(queueFile).toString()
                        "add" -> {
                            val rawEntry = call.argument<String>("entry")
                                ?: throw IllegalArgumentException("Entry is required.")
                            addEntry(queueFile, JSONObject(rawEntry))
                        }
                        "remove" -> {
                            val id = call.argument<String>("id")
                                ?: throw IllegalArgumentException("Entry id is required.")
                            removeEntry(queueFile, id)
                        }
                        else -> null
                    }
                    runOnUiThread { result.success(response) }
                } catch (error: IOException) {
                    runOnUiThread {
                        result.error(
                            "pending_queue_storage_failed",
                            "Could not access locally saved entries.",
                            null,
                        )
                    }
                } catch (error: JSONException) {
                    runOnUiThread {
                        result.error(
                            "pending_queue_data_invalid",
                            "Locally saved entries are invalid.",
                            null,
                        )
                    }
                } catch (error: IllegalArgumentException) {
                    runOnUiThread {
                        result.error(
                            "pending_queue_request_invalid",
                            "The pending entry request is invalid.",
                            null,
                        )
                    }
                }
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.sadaqat_app/reference_data",
        ).setMethodCallHandler { call, result ->
            if (call.method !in setOf("load", "save")) {
                result.notImplemented()
                return@setMethodCallHandler
            }

            queueExecutor.execute {
                try {
                    val userId = call.argument<String>("user_id")
                        ?: throw IllegalArgumentException("User id is required.")
                    if (!userId.matches(
                            Regex("[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}"),
                        )
                    ) {
                        throw IllegalArgumentException("Invalid user id.")
                    }
                    val key = call.argument<String>("key")
                        ?: throw IllegalArgumentException("Cache key is required.")
                    if (key !in setOf("customers", "delivery_catalog")) {
                        throw IllegalArgumentException("Invalid cache key.")
                    }
                    val file = AtomicFile(File(filesDir, "reference_$userId.json"))
                    val response = when (call.method) {
                        "load" -> readReferenceData(file).optString(key, null)
                        "save" -> {
                            val value = call.argument<String>("value")
                                ?: throw IllegalArgumentException("Cache value is required.")
                            val data = readReferenceData(file)
                            data.put(key, value)
                            writeReferenceData(file, data)
                            true
                        }
                        else -> null
                    }
                    runOnUiThread { result.success(response) }
                } catch (error: IOException) {
                    runOnUiThread {
                        result.error(
                            "reference_data_storage_failed",
                            "Could not access locally saved reference data.",
                            null,
                        )
                    }
                } catch (error: JSONException) {
                    runOnUiThread {
                        result.error(
                            "reference_data_invalid",
                            "Locally saved reference data is invalid.",
                            null,
                        )
                    }
                } catch (error: IllegalArgumentException) {
                    runOnUiThread {
                        result.error(
                            "reference_data_request_invalid",
                            "The reference data request is invalid.",
                            null,
                        )
                    }
                }
            }
        }
    }

    override fun onDestroy() {
        queueExecutor.shutdown()
        super.onDestroy()
    }

    private fun readQueue(file: AtomicFile): JSONArray {
        if (!file.baseFile.exists()) return JSONArray()
        return file.openRead().bufferedReader(Charsets.UTF_8).use {
            JSONArray(it.readText())
        }
    }

    private fun writeQueue(file: AtomicFile, entries: JSONArray) {
        val output = file.startWrite()
        try {
            output.write(entries.toString().toByteArray(Charsets.UTF_8))
            file.finishWrite(output)
        } catch (error: IOException) {
            file.failWrite(output)
            throw error
        }
    }

    private fun addEntry(file: AtomicFile, entry: JSONObject): Boolean {
        val id = entry.optString("id")
        if (id.isEmpty()) throw IllegalArgumentException("Entry id is required.")

        val entries = readQueue(file)
        for (index in 0 until entries.length()) {
            if (entries.optJSONObject(index)?.optString("id") == id) return true
        }
        entries.put(entry)
        writeQueue(file, entries)
        return true
    }

    private fun removeEntry(file: AtomicFile, id: String): Boolean {
        val entries = readQueue(file)
        val remaining = JSONArray()
        var removed = false
        for (index in 0 until entries.length()) {
            val entry = entries.optJSONObject(index)
            if (entry?.optString("id") == id) {
                removed = true
            } else if (entry != null) {
                remaining.put(entry)
            }
        }
        if (removed) writeQueue(file, remaining)
        return true
    }

    private fun readReferenceData(file: AtomicFile): JSONObject {
        if (!file.baseFile.exists()) return JSONObject()
        return file.openRead().bufferedReader(Charsets.UTF_8).use {
            JSONObject(it.readText())
        }
    }

    private fun writeReferenceData(file: AtomicFile, data: JSONObject) {
        val output = file.startWrite()
        try {
            output.write(data.toString().toByteArray(Charsets.UTF_8))
            file.finishWrite(output)
        } catch (error: IOException) {
            file.failWrite(output)
            throw error
        }
    }
}
