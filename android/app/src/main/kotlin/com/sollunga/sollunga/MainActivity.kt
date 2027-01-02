package com.sollunga.sollunga

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Opens the Claude app for "Practise with Claude" (see
        // lib/services/claude_app.dart). Each answer says whether it opened.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sollunga/claude")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openApp" -> result.success(openClaude())
                    "openStore" -> result.success(
                        view("market://details?id=$CLAUDE_APP") ||
                            view("https://play.google.com/store/apps/details?id=$CLAUDE_APP"))
                    "openWebsite" -> result.success(view("https://claude.ai/new"))
                    else -> result.notImplemented()
                }
            }
    }

    // False when Claude isn't installed. Android 11 and newer also need the
    // <package> line in AndroidManifest.xml to see it.
    private fun openClaude(): Boolean {
        val intent = packageManager.getLaunchIntentForPackage(CLAUDE_APP) ?: return false
        return start(intent)
    }

    private fun view(address: String): Boolean =
        start(Intent(Intent.ACTION_VIEW, Uri.parse(address))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))

    private fun start(intent: Intent): Boolean =
        try {
            startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        } catch (e: SecurityException) {
            false
        }

    private companion object {
        const val CLAUDE_APP = "com.anthropic.claude"
    }
}
