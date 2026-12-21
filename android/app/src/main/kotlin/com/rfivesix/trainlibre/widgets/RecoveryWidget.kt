package com.rfivesix.trainlibre.widgets

import android.graphics.BitmapFactory
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceModifier
import androidx.glance.LocalContext
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.layout.ContentScale
import androidx.glance.text.TextAlign
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxHeight
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import com.rfivesix.trainlibre.R
import com.rfivesix.trainlibre.widgets.glance.SnapshotWidget
import com.rfivesix.trainlibre.widgets.glance.contentHeight
import com.rfivesix.trainlibre.widgets.glance.contentWidth
import com.rfivesix.trainlibre.widgets.glance.openOnTap
import com.rfivesix.trainlibre.widgets.snapshot.HomeWidgetRecoveryState
import com.rfivesix.trainlibre.widgets.snapshot.HomeWidgetSnapshot
import com.rfivesix.trainlibre.widgets.snapshot.HomeWidgetStore
import com.rfivesix.trainlibre.widgets.theme.RoundedShape
import com.rfivesix.trainlibre.widgets.theme.StatsActionPill
import com.rfivesix.trainlibre.widgets.theme.StatsHeader
import com.rfivesix.trainlibre.widgets.theme.StatsPalette
import com.rfivesix.trainlibre.widgets.theme.StatsTheme
import com.rfivesix.trainlibre.widgets.theme.provider
import com.rfivesix.trainlibre.widgets.theme.roundedBackground
import com.rfivesix.trainlibre.widgets.theme.statsWidgetContainer

/** Separate launcher entry for the square, map-only widget. */
class RecoveryMapWidget : RecoveryWidget(mapOnly = true)

class RecoveryMapWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = RecoveryMapWidget()
}

open class RecoveryWidget(private val mapOnly: Boolean = false) : SnapshotWidget() {
    @Composable
    override fun Content(snapshot: HomeWidgetSnapshot?) {
        val context = LocalContext.current
        val palette = StatsPalette.of(context)
        val recovery = snapshot?.recovery
        val states = recovery?.takeIf { it.hasData }?.states.orEmpty()
        val frame = GlanceModifier
            .statsWidgetContainer(palette, padding = if (mapOnly) 6.dp else StatsTheme.padding)
            .openOnTap(WidgetDeepLinks.RECOVERY)
        if (states.isEmpty()) {
            if (mapOnly) {
                Box(modifier = frame, contentAlignment = Alignment.Center) {
                    Text(
                        text = context.getString(R.string.widget_recovery_empty_body),
                        modifier = GlanceModifier.padding(6.dp),
                        style = TextStyle(fontSize = 12.sp, textAlign = TextAlign.Center, color = palette.onSurface.provider()),
                    )
                }
            } else {
                Column(modifier = frame) {
                    StatsHeader(title = context.getString(R.string.widget_recovery_name), palette = palette)
                    Spacer(GlanceModifier.height(StatsTheme.rowSpacing))
                    val height = contentHeight() - StatsTheme.headerHeight - StatsTheme.rowSpacing
                    EmptyBody(palette, GlanceModifier.fillMaxWidth().defaultWeight(), height < 76.dp)
                }
            }
            return
        }

        val map = recovery?.heatmapImageName
            ?.let { HomeWidgetStore.sharedFile(context, it) }
            ?.takeIf { it.isFile }
            ?.let { runCatching { BitmapFactory.decodeFile(it.path) }.getOrNull() }
        val compact = contentHeight() < 116.dp || contentWidth() < 280.dp
        Row(modifier = frame, verticalAlignment = Alignment.CenterVertically) {
            // Old snapshots lack an image. Show the real counts until the next sync.
            if (!mapOnly || map == null) {
                val column = if (map == null) GlanceModifier.fillMaxSize()
                    else GlanceModifier.width(contentWidth() * 0.55f).fillMaxHeight()
                Column(modifier = column) {
                    if (!mapOnly) {
                        Text(
                            text = context.getString(R.string.widget_recovery_name),
                            maxLines = 1,
                            style = StatsTheme.titleStyle.copy(
                                fontSize = if (compact) 13.sp else 16.sp,
                                color = palette.onSurface.provider(),
                            ),
                        )
                    }
                    states.forEachIndexed { index, state ->
                        if (index > 0 || !mapOnly) {
                            Spacer(GlanceModifier.height(if (compact) 3.dp else if (index == 0) 9.dp else 5.dp))
                        }
                        StatePill(state, palette, GlanceModifier.fillMaxWidth().defaultWeight(), compact)
                    }
                }
            }
            if (map != null) {
                if (!mapOnly) Spacer(GlanceModifier.width(StatsTheme.rowSpacing))
                Image(
                    provider = ImageProvider(map),
                    contentDescription = if (mapOnly) states.joinToString { "${it.count} ${it.label}" } else null,
                    contentScale = ContentScale.Fit,
                    modifier = GlanceModifier.defaultWeight().fillMaxHeight(),
                )
            }
        }
    }

    @Composable
    private fun StatePill(
        state: HomeWidgetRecoveryState,
        palette: StatsPalette,
        modifier: GlanceModifier,
        compact: Boolean,
    ) {
        Box(
            modifier = modifier
                .roundedBackground(palette.stateBorder(state.colorHex), RoundedShape.PillStroke)
                .padding(1.dp),
        ) {
            Row(
                modifier = GlanceModifier.fillMaxSize()
                    .roundedBackground(palette.secondarySurface, RoundedShape.Pill)
                    .padding(horizontal = if (compact) 6.dp else 10.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    text = state.count.toString(),
                    modifier = GlanceModifier.width(if (compact) 19.dp else 24.dp),
                    maxLines = 1,
                    style = StatsTheme.headlineStyle.copy(
                        fontSize = if (compact) 14.sp else 18.sp,
                        textAlign = TextAlign.Center,
                        color = palette.stateColor(state.colorHex).provider(),
                    ),
                )
                Spacer(GlanceModifier.width(if (compact) 5.dp else 9.dp))
                Text(
                    text = state.label,
                    maxLines = 1,
                    style = TextStyle(
                        fontSize = if (compact) 12.sp else 14.sp,
                        fontWeight = FontWeight.Medium,
                        color = palette.onSurface.provider(),
                    ),
                )
            }
        }
    }

    /** No workout has been logged yet, so there is nothing to recover from. */
    @Composable
    private fun EmptyBody(palette: StatsPalette, modifier: GlanceModifier, compact: Boolean) {
        val context = LocalContext.current
        val startWorkout = WidgetDeepLinks.action(QuickAction.StartWorkout.key)
        val label = context.getString(R.string.widget_start_workout)
        Column(
            modifier = modifier
                .roundedBackground(palette.secondarySurface, RoundedShape.Pill)
                .padding(horizontal = 12.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                text = context.getString(R.string.widget_recovery_empty_body),
                maxLines = 2,
                style = TextStyle(
                    fontSize = if (compact) 11.sp else 12.sp,
                    color = palette.secondaryText.provider(),
                ),
            )
            if (compact) {
                Text(
                    text = label,
                    maxLines = 1,
                    modifier = GlanceModifier.openOnTap(startWorkout),
                    style = TextStyle(
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        color = palette.accent.provider(),
                    ),
                )
            } else {
                Spacer(GlanceModifier.height(9.dp))
                StatsActionPill(label = label, deepLink = startWorkout, palette = palette)
            }
        }
    }
}

class RecoveryWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = RecoveryWidget()
}
