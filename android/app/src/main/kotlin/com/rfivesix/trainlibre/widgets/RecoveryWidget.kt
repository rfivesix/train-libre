package com.rfivesix.trainlibre.widgets

import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceModifier
import androidx.glance.LocalContext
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
import com.rfivesix.trainlibre.widgets.theme.RoundedShape
import com.rfivesix.trainlibre.widgets.theme.StatsActionPill
import com.rfivesix.trainlibre.widgets.theme.StatsHeader
import com.rfivesix.trainlibre.widgets.theme.StatsPalette
import com.rfivesix.trainlibre.widgets.theme.StatsTheme
import com.rfivesix.trainlibre.widgets.theme.provider
import com.rfivesix.trainlibre.widgets.theme.roundedBackground
import com.rfivesix.trainlibre.widgets.theme.statsWidgetContainer

/**
 * The muscle readiness card.
 *
 * Port of `RecoveryWidget` in `ios/TrainLibreLiveActivity/RecoveryWidget.swift`.
 * Composed rather than drawn: the pills are text on a bordered surface, which
 * Glance can express, and keeping them as real text means they scale with the
 * user's font size and are readable by TalkBack.
 */
class RecoveryWidget : SnapshotWidget() {

    @Composable
    override fun Content(snapshot: HomeWidgetSnapshot?) {
        val context = LocalContext.current
        val palette = StatsPalette.of(context)
        val recovery = snapshot?.recovery
        val hasData = recovery != null && recovery.hasData && recovery.states.isNotEmpty()

        Column(
            modifier = GlanceModifier
                .statsWidgetContainer(palette)
                .openOnTap(WidgetDeepLinks.RECOVERY),
        ) {
            StatsHeader(
                title = context.getString(R.string.widget_recovery_name),
                palette = palette,
                chip = if (hasData) context.getString(R.string.widget_recovery_chip) else null,
            )
            Spacer(GlanceModifier.height(StatsTheme.rowSpacing))

            val body = GlanceModifier.fillMaxWidth().defaultWeight()
            val height = contentHeight() - StatsTheme.headerHeight - StatsTheme.rowSpacing
            val compact = height < 76.dp
            if (hasData) {
                Row(modifier = body) {
                    recovery.states.forEachIndexed { index, state ->
                        if (index > 0) Spacer(GlanceModifier.width(StatsTheme.rowSpacing))
                        StatePill(
                            state = state,
                            palette = palette,
                            modifier = GlanceModifier.defaultWeight().fillMaxHeight(),
                            compact = compact,
                        )
                    }
                }
            } else {
                EmptyBody(palette, body, compact)
            }
        }
    }

    /**
     * One of the three readiness counts — count, label, share.
     *
     * Two nested boxes rather than one bordered shape: a `ColorFilter` tints a
     * whole drawable, so a fill and a border that need different colours cannot
     * share one. The outer box is the ring, the inner one covers all but a
     * hairline of it.
     */
    @Composable
    private fun StatePill(
        state: HomeWidgetRecoveryState,
        palette: StatsPalette,
        modifier: GlanceModifier,
        compact: Boolean,
    ) {
        val width = contentWidth()
        Box(
            modifier = modifier
                .roundedBackground(palette.stateBorder(state.colorHex), RoundedShape.PillStroke)
                .padding(1.dp),
        ) {
            Column(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .roundedBackground(palette.secondarySurface, RoundedShape.Pill)
                    .padding(horizontal = if (width < 300.dp) 6.dp else 10.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                val countStyle = StatsTheme.headlineStyle.copy(
                    fontSize = if (compact) 15.sp else 18.sp,
                    color = palette.stateColor(state.colorHex).provider(),
                )
                val shareStyle = TextStyle(fontSize = 12.sp, color = palette.secondaryText.provider())
                // At the minimum widget height only two lines fit below the header.
                if (compact) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(state.count.toString(), maxLines = 1, style = countStyle)
                        Spacer(GlanceModifier.width(4.dp))
                        Text("${state.percent}%", maxLines = 1, style = shareStyle)
                    }
                } else {
                    Text(state.count.toString(), maxLines = 1, style = countStyle)
                    Spacer(GlanceModifier.height(3.dp))
                }
                Text(
                    text = state.label,
                    maxLines = 1,
                    style = TextStyle(
                        fontSize = when {
                            width < 250.dp -> 10.sp
                            compact || width < 300.dp -> 12.sp
                            else -> 14.sp
                        },
                        fontWeight = FontWeight.Medium,
                        color = palette.onSurface.provider(),
                    ),
                )
                if (!compact) {
                    Spacer(GlanceModifier.height(3.dp))
                    Text("${state.percent}%", maxLines = 1, style = shareStyle)
                }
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
