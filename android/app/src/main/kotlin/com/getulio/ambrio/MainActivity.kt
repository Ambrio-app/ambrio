package com.getulio.ambrio

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Bloqueio de captura (feat 0061): FLAG_SECURE impede print e gravação e esconde a miniatura nos recentes.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ambrio/captura").setMethodCallHandler { call, result ->
            if (call.method == "block") {
                val on = call.arguments as? Boolean ?: false
                runOnUiThread {
                    if (on) {
                        window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                }
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }
}
