package com.rfivesix.trainlibre

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Switches between the launcher `<activity-alias>` components declared in
 * `AndroidManifest.xml` without disabling `.MainActivity` or killing the app.
 */
object AppIconManager {
    const val CHANNEL_NAME = "trainlibre.app/icon"

    private const val DEFAULT_ALIAS = ".LauncherDefault"

    private val aliasToIconName: LinkedHashMap<String, String?> = linkedMapOf(
        DEFAULT_ALIAS to null,
        ".LauncherBlue" to "trainlibre_blue",
        ".LauncherGold" to "trainlibre_gold",
        ".LauncherGray" to "trainlibre_gray",
        ".LauncherOrange" to "trainlibre_orange",
        ".LauncherPurple" to "trainlibre_purple",
        ".LauncherRed" to "trainlibre_red",
        ".LauncherRose" to "trainlibre_rose",
        ".LauncherTeal" to "trainlibre_teal",
        ".LauncherWhite" to "trainlibre_white",
    )

    private val iconNameToAlias: Map<String?, String> =
        aliasToIconName.entries.associate { (alias, iconName) -> iconName to alias }

    fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isSupported" -> result.success(true)
            "getCurrentIcon" -> result.success(getCurrentIconName(context))
            "setIcon" -> {
                val rawIconName = call.argument<Any?>("iconName")
                if (rawIconName != null && rawIconName !is String) {
                    result.error("invalid_icon", "Expected a string or null iconName.", null)
                    return
                }
                val requestedName = rawIconName as String?
                val targetAlias = iconNameToAlias[requestedName]
                if (targetAlias == null) {
                    result.error("invalid_icon", "Unknown app icon: $requestedName", null)
                    return
                }
                try {
                    applyAlias(context, targetAlias)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("set_icon_failed", e.message, null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun isAliasEnabled(context: Context, alias: String): Boolean {
        val state = context.packageManager.getComponentEnabledSetting(
            ComponentName(context.packageName, "${context.packageName}$alias"),
        )
        return when (state) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED -> false
            else -> alias == DEFAULT_ALIAS
        }
    }

    private fun getCurrentIconName(context: Context): String? {
        for ((alias, iconName) in aliasToIconName) {
            if (isAliasEnabled(context, alias)) {
                return iconName
            }
        }
        return null
    }

    private fun applyAlias(context: Context, targetAlias: String) {
        val enabledAliases = aliasToIconName.keys.filter { isAliasEnabled(context, it) }
        if (enabledAliases.size == 1 && enabledAliases.first() == targetAlias) {
            return
        }

        val pm = context.packageManager
        val pkg = context.packageName
        val flags = PackageManager.DONT_KILL_APP

        // Enable the target launcher alias before disabling previous ones so the
        // app never briefly has zero active launcher entries.
        if (!isAliasEnabled(context, targetAlias)) {
            pm.setComponentEnabledSetting(
                ComponentName(pkg, "$pkg$targetAlias"),
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                flags,
            )
        }

        for (alias in aliasToIconName.keys) {
            if (alias == targetAlias) continue
            if (isAliasEnabled(context, alias)) {
                pm.setComponentEnabledSetting(
                    ComponentName(pkg, "$pkg$alias"),
                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                    flags,
                )
            }
        }
    }
}
