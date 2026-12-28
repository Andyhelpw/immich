package app.alextran.immich

import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

object LauncherIcon {
  private fun component(context: Context) =
    ComponentName(context.packageName, "${context.packageName}.MainActivityLauncher")

  fun isVisible(context: Context): Boolean =
    context.packageManager.getComponentEnabledSetting(component(context)) !=
      PackageManager.COMPONENT_ENABLED_STATE_DISABLED

  fun setVisible(context: Context, visible: Boolean) {
    context.packageManager.setComponentEnabledSetting(
      component(context),
      if (visible) PackageManager.COMPONENT_ENABLED_STATE_ENABLED else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
      PackageManager.DONT_KILL_APP,
    )
  }
}

class ZeroLauncherTileService : TileService() {
  override fun onStartListening() {
    super.onStartListening()
    refreshTile()
  }

  override fun onClick() {
    super.onClick()
    LauncherIcon.setVisible(this, true)
    refreshTile()
    val launchIntent = packageManager.getLaunchIntentForPackage(packageName) ?: return
    launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
      val pendingIntent =
        PendingIntent.getActivity(
          this,
          0,
          launchIntent,
          PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
      startActivityAndCollapse(pendingIntent)
    } else {
      @Suppress("DEPRECATION")
      startActivityAndCollapse(launchIntent)
    }
  }

  private fun refreshTile() {
    val tile = qsTile ?: return
    tile.label = getString(R.string.zero_tile_label)
    tile.state = if (LauncherIcon.isVisible(this)) Tile.STATE_INACTIVE else Tile.STATE_ACTIVE
    tile.updateTile()
  }
}
