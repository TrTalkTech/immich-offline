package app.alextran.immich.fork

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Switches the launcher icon between two activity-aliases.
 * Both aliases stay in the APK; only one is enabled at a time.
 *
 * Class names match the manifest aliases (namespace app.alextran.immich),
 * not the applicationId, which is app.alextran.immich.offline.
 */
object LauncherIconSwitcher {
  private const val channelName = "app.alextran.immich.offline/launcher_icon"
  const val originalClass = "app.alextran.immich.LauncherOriginal"
  const val monoClass = "app.alextran.immich.LauncherMono"

  fun register(context: Context, messenger: BinaryMessenger) {
    MethodChannel(messenger, channelName).setMethodCallHandler { call, result ->
      when (call.method) {
        "getStyle" -> result.success(currentStyle(context))
        "setStyle" -> {
          val style = call.arguments as? String
          if (style != "mono" && style != "original") {
            result.error("bad_style", "expected mono or original", null)
            return@setMethodCallHandler
          }
          apply(context, style)
          result.success(currentStyle(context))
        }
        else -> result.notImplemented()
      }
    }
  }

  fun apply(context: Context, style: String) {
    if (currentStyle(context) == style) {
      return
    }
    val enableClass = if (style == "mono") monoClass else originalClass
    val disableClass = if (style == "mono") originalClass else monoClass
    val pm = context.packageManager
    val pkg = context.packageName
    // Enable the new icon before disabling the old one so the launcher never has zero icons.
    pm.setComponentEnabledSetting(
      ComponentName(pkg, enableClass),
      PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
      PackageManager.DONT_KILL_APP,
    )
    pm.setComponentEnabledSetting(
      ComponentName(pkg, disableClass),
      PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
      PackageManager.DONT_KILL_APP,
    )
  }

  fun currentStyle(context: Context): String {
    val pm = context.packageManager
    val pkg = context.packageName
    val monoOn = isEnabled(pm, ComponentName(pkg, monoClass), manifestDefault = true)
    val originalOn = isEnabled(pm, ComponentName(pkg, originalClass), manifestDefault = false)
    return if (originalOn && !monoOn) "original" else "mono"
  }

  private fun isEnabled(pm: PackageManager, component: ComponentName, manifestDefault: Boolean): Boolean {
    return when (pm.getComponentEnabledSetting(component)) {
      PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
      PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> manifestDefault
      else -> false
    }
  }
}
