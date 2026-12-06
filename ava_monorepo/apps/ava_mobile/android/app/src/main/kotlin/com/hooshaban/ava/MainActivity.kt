package com.hooshaban.ava

import com.hooshaban.ava.platform.AndroidHardwareBridge
import com.hooshaban.ava.platform.AndroidSecurityKeystore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val hardwareChannelName = "com.hooshaban.ava/hardware"
    private val securityChannelName = "com.hooshaban.ava/security"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val hardwareBridge = AndroidHardwareBridge(applicationContext)
        val keystoreBridge = AndroidSecurityKeystore()

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, hardwareChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getHardwareSnapshot" -> result.success(hardwareBridge.getHardwareSnapshot())
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, securityChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "ensureDeviceMasterKey" -> {
                        keystoreBridge.ensureMasterKeyExists()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
