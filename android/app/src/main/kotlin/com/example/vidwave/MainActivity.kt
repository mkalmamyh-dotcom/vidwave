package com.example.vidwave

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pending: String? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        pending = shared(intent)
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, "share").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "initial") { result.success(pending); pending = null }
                else result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        shared(intent)?.let { channel?.invokeMethod("shared", it) }
    }

    private fun shared(i: Intent?) =
        if (i?.action == Intent.ACTION_SEND) i.getStringExtra(Intent.EXTRA_TEXT) else null
}
