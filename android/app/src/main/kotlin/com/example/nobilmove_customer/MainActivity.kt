package com.nobilmove.app 

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.google.firebase.pnv.FirebasePhoneNumberVerification

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.nobilmove.app/pnv"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            val fpnv = FirebasePhoneNumberVerification.getInstance()

            when (call.method) {
                "initTestSession" -> {
                    val token = call.argument<String>("token")
                    if (token != null) {
                        try {
                            fpnv.enableTestSession(token)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("INIT_ERROR", e.message, null)
                        }
                    } else {
                        result.error("INVALID_TOKEN", "Token is null", null)
                    }
                }

                "checkSupport" -> {
                    fpnv.getVerificationSupportInfo().addOnSuccessListener { results ->
                        val isSupported = results.any { it.isSupported() }
                        result.success(isSupported)
                    }.addOnFailureListener { e ->
                        result.error("SUPPORT_CHECK_FAILED", e.message, null)
                    }
                }

                "verifyPhone" -> {
                    fpnv.getVerifiedPhoneNumber(this).addOnSuccessListener { res ->
                        val map = mapOf(
                            "phoneNumber" to res.getPhoneNumber(),
                            "token" to res.getToken()
                        )
                        result.success(map)
                    }.addOnFailureListener { e ->
                        result.error("VERIFY_FAILED", e.message, null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }
}