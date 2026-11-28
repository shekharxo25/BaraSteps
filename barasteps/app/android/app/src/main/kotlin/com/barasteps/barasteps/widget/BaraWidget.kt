package com.barasteps.barasteps.widget

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.text.format.DateFormat
import android.util.TypedValue
import android.widget.RemoteViews
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.ColorFilter
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalSize
import androidx.glance.action.Action
import androidx.glance.action.clickable
import androidx.glance.appwidget.AndroidRemoteViews
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.color.ColorProvider as DayNightColor
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.ContentScale
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.semantics.contentDescription
import androidx.glance.semantics.semantics
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.barasteps.barasteps.MainActivity
import com.barasteps.barasteps.R
import java.time.Instant
import java.time.ZoneId
import java.util.Locale

/**
 * The BaraSteps home-screen widget (W4): one Glance widget, responsive at
 * 2x2, 4x2 and 4x3, same layout and art as iOS small / medium / large, light
 * and dark. RemoteViews can't animate, so it changes in place on each refresh.
 *
 * Data: the snapshot bara_health and the app write to SharedPreferences
 * `HomeWidgetPreferences` / `bara.widgetSnapshot` (never Health Connect
 * directly). Refreshed by bara_health's broadcast (see [BaraWidgetReceiver]),
 * by `updatePeriodMillis` (time-of-day pose and light) and by the app.
 */
class BaraWidget : GlanceAppWidget() {

    override val sizeMode = SizeMode.Responsive(setOf(SMALL, MEDIUM, LARGE))

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val data = load(context)
        provideContent { WidgetContent(context, data) }
    }

    companion object {
        val SMALL = DpSize(110.dp, 110.dp)
        val MEDIUM = DpSize(250.dp, 110.dp)
        val LARGE = DpSize(250.dp, 240.dp)

        fun load(context: Context, now: Instant = Instant.now()): Data {
            val prefs = context.getSharedPreferences(WidgetSnapshot.PREFS, Context.MODE_PRIVATE)
            val snapshot = prefs.getString(WidgetSnapshot.KEY, null)?.let {
                try {
                    WidgetSnapshot.parse(it)
                } catch (e: SnapshotException) {
                    null // Another schema version or bad JSON: show "connect" rather than wrong numbers.
                }
            }
            val week = WidgetWeek.parse(prefs.getString(WidgetWeek.KEY, null))
            val locale = Locale.getDefault()
            val model = WidgetModel.make(snapshot, now, ZoneId.systemDefault(), locale, DateFormat.is24HourFormat(context))
            return Data(model, week, NumberStyle.of(locale))
        }
    }

    data class Data(val model: WidgetModel, val week: WidgetWeek?, val numbers: NumberStyle)
}

// ---------------------------------------------------------------------------
// Colours: generated tokens (day = full colour, night = dark), see BaraTokens.kt

private object C {
    private val day = BaraTokens.WidgetPalettes.color
    private val night = BaraTokens.WidgetPalettes.dark
    private fun p(d: Long, n: Long) = DayNightColor(day = Color(d), night = Color(n))

    val text = p(day.text, night.text)
    val text2 = p(day.text2, night.text2)
    val ring = p(day.ring, night.ring)
    val track = p(day.track, night.track)
    val chipText = p(day.chipText, night.chipText)
    val buttonText = p(day.buttonText, night.buttonText)
    val goalBar = p(day.goalBar, night.goalBar)
    val pastBar = DayNightColor(day = Color(day.text2).copy(alpha = 0.35f), night = Color(night.text2).copy(alpha = 0.35f))
}

private fun deepLink(context: Context, path: String): Action =
    actionStartActivity(Intent(Intent.ACTION_VIEW, Uri.parse("barasteps://app/$path"), context, MainActivity::class.java))

private fun poseDrawable(pose: BaraPose): Int = when (pose) {
    BaraPose.WAKING -> R.drawable.bara_waking
    BaraPose.WALKING -> R.drawable.bara_walking
    BaraPose.GOAL -> R.drawable.bara_goal
    BaraPose.SLEEPING -> R.drawable.bara_sleeping
    BaraPose.RESTING -> R.drawable.bara_resting
    BaraPose.ENCOURAGING -> R.drawable.bara_encouraging
}

private fun lightDrawable(light: SceneLight): Int = when (light) {
    SceneLight.MORNING -> R.drawable.bara_light_morning
    SceneLight.MIDDAY -> R.drawable.bara_light_midday
    SceneLight.GOLDEN -> R.drawable.bara_light_golden
    SceneLight.NIGHT -> R.drawable.bara_light_night
}

@Composable
private fun WidgetContent(context: Context, data: BaraWidget.Data) {
    val size = LocalSize.current
    val m = data.model
    val copy = WidgetCopy(data.numbers)
    val wide = size.width >= BaraWidget.MEDIUM.width
    val tall = wide && size.height >= BaraWidget.LARGE.height
    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(ImageProvider(R.drawable.bara_widget_background))
            .cornerRadius(BaraTokens.WidgetRadius.android.dp)
            .clickable(deepLink(context, if (m.connected) "today" else "connect-health"))
            .semantics { contentDescription = copy.homeLabel(m) },
    ) {
        when {
            !m.connected -> NotConnected(m, copy, wide)
            wide -> Wide(context, data, copy, tall)
            else -> Small(context, data, copy)
        }
    }
}

// ---------------------------------------------------------------------------
// 2x2: ring, steps, streak chip (not in the holdout's control arm), Bara in the hot-spring strip

@Composable
private fun Small(context: Context, data: BaraWidget.Data, copy: WidgetCopy) {
    val m = data.model
    Box(modifier = GlanceModifier.fillMaxSize(), contentAlignment = Alignment.BottomStart) {
        Scene(R.drawable.scene_small, m.light, GlanceModifier.fillMaxWidth().height(BaraTokens.WidgetSpacing.smallSceneHeight.dp))
    }
    Column(
        modifier = GlanceModifier.fillMaxSize().padding(
            start = BaraTokens.WidgetSpacing.smallInset.dp,
            top = BaraTokens.WidgetSpacing.smallInset.dp,
            end = BaraTokens.WidgetSpacing.chipInset.dp,
        ),
    ) {
        Row(modifier = GlanceModifier.fillMaxWidth(), verticalAlignment = Alignment.Top) {
            Box(modifier = GlanceModifier.size(44.dp), contentAlignment = Alignment.Center) {
                AndroidRemoteViews(ringViews(context, m.goalFraction), GlanceModifier.size(44.dp))
                Icon(R.drawable.ic_bara_paw, 16.dp, C.ring)
            }
            Spacer(modifier = GlanceModifier.defaultWeight())
            if (m.streakOn) StreakChip(m.streak, showsDays = false)
        }
        Spacer(modifier = GlanceModifier.height(4.dp))
        StepsNumber(context, copy.steps(m), BaraTokens.Typography.widgetNumberSmall)
        Text(copy.smallCaption(m), style = caption(12), maxLines = 1)
    }
    Box(modifier = GlanceModifier.fillMaxSize(), contentAlignment = Alignment.BottomEnd) {
        Image(
            provider = ImageProvider(poseDrawable(m.pose)),
            contentDescription = null,
            modifier = GlanceModifier.size(BaraTokens.WidgetSpacing.baraSmall.dp),
        )
    }
}

// ---------------------------------------------------------------------------
// 4x2 / 4x3: steps, trail with paw, stop line, Start walk, streak (unless streakOn is false), Bara;
// 4x3 adds the week

@Composable
private fun Wide(context: Context, data: BaraWidget.Data, copy: WidgetCopy, tall: Boolean) {
    val m = data.model
    val panelW = BaraTokens.WidgetSpacing.panelWidthAndroid.dp
    val panelH = BaraTokens.WidgetSpacing.panelHeight.dp
    Box(modifier = GlanceModifier.fillMaxSize(), contentAlignment = Alignment.TopEnd) {
        Scene(R.drawable.scene_wide, m.light, GlanceModifier.width(panelW).height(panelH))
    }
    Box(
        modifier = GlanceModifier.fillMaxSize().padding(
            top = BaraTokens.WidgetSpacing.baraTopAndroid.dp,
            end = BaraTokens.WidgetSpacing.baraRightAndroid.dp,
        ),
        contentAlignment = Alignment.TopEnd,
    ) {
        Image(
            provider = ImageProvider(poseDrawable(m.pose)),
            contentDescription = null,
            modifier = GlanceModifier.size(BaraTokens.WidgetSpacing.baraMediumAndroid.dp),
        )
    }
    Column(modifier = GlanceModifier.fillMaxSize().padding(start = BaraTokens.WidgetSpacing.mediumInset.dp, top = 14.dp, end = BaraTokens.WidgetSpacing.mediumInset.dp)) {
        Column(modifier = GlanceModifier.width(COLUMN_WIDTH)) {
            StepsNumber(context, copy.steps(m), BaraTokens.Typography.widgetNumberMedium)
            Text(copy.wideCaption(m), style = caption(13), maxLines = 1)
            Spacer(modifier = GlanceModifier.height(BaraTokens.WidgetSpacing.trailTop.dp - 6.dp))
            Trail(context, m)
            Spacer(modifier = GlanceModifier.height(BaraTokens.WidgetSpacing.stopLineTop.dp - 6.dp))
            Text(copy.stopLine(m), style = caption(12), maxLines = 1)
            Spacer(modifier = GlanceModifier.height(BaraTokens.WidgetSpacing.actionsTop.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                StartWalk(context)
                if (m.streakOn) {
                    Spacer(modifier = GlanceModifier.width(BaraTokens.WidgetSpacing.rowGap.dp))
                    StreakChip(m.streak, showsDays = true)
                }
            }
        }
        if (tall) {
            Spacer(modifier = GlanceModifier.height(14.dp))
            Week(data)
        }
    }
}

private val COLUMN_WIDTH: Dp = 190.dp

@Composable
private fun Trail(context: Context, m: WidgetModel) {
    val w = COLUMN_WIDTH
    val bubble = BaraTokens.WidgetSpacing.pawBubble.dp
    Box(modifier = GlanceModifier.width(w).height(bubble), contentAlignment = Alignment.CenterStart) {
        AndroidRemoteViews(trailViews(context, m.journeyFraction), GlanceModifier.width(w).height(BaraTokens.WidgetSpacing.trailHeight.dp))
        m.stopMark?.let { mark ->
            Box(modifier = GlanceModifier.padding(start = (w.value * mark.toFloat() - 3f).coerceAtLeast(0f).dp)) {
                Image(ImageProvider(R.drawable.bara_stop_dot), null, GlanceModifier.size(6.dp))
            }
        }
        Box(modifier = GlanceModifier.padding(start = (w.value * m.journeyFraction.toFloat() - bubble.value / 2).coerceIn(0f, w.value - bubble.value).dp)) {
            Box(
                modifier = GlanceModifier.size(bubble).background(ImageProvider(R.drawable.bara_paw_bubble)),
                contentAlignment = Alignment.Center,
            ) {
                Icon(R.drawable.ic_bara_paw, 12.dp, C.ring)
            }
        }
    }
}

@Composable
private fun StartWalk(context: Context) {
    Row(
        modifier = GlanceModifier
            .height(30.dp)
            .background(ImageProvider(R.drawable.bara_button))
            .padding(start = 10.dp, end = 12.dp)
            .clickable(deepLink(context, "walk?start=1"))
            .semantics { contentDescription = "Start walk" },
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(R.drawable.ic_bara_play, 12.dp, C.buttonText)
        Spacer(modifier = GlanceModifier.width(5.dp))
        Text("Start walk", style = TextStyle(color = C.buttonText, fontSize = 13.sp, fontWeight = FontWeight.Medium))
    }
}

@Composable
private fun StreakChip(streak: Int, showsDays: Boolean) {
    Row(
        modifier = GlanceModifier
            .height(if (showsDays) 30.dp else 24.dp)
            .background(ImageProvider(if (showsDays) R.drawable.bara_chip_pill else R.drawable.bara_chip))
            .padding(horizontal = if (showsDays) 9.dp else 8.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(R.drawable.ic_bara_leaf, 13.dp, C.chipText)
        Spacer(modifier = GlanceModifier.width(4.dp))
        Text(streak.toString(), style = TextStyle(color = C.chipText, fontSize = 13.sp, fontWeight = FontWeight.Bold))
        if (showsDays) {
            Spacer(modifier = GlanceModifier.width(4.dp))
            Text("days", style = TextStyle(color = C.chipText, fontSize = 12.sp, fontWeight = FontWeight.Medium))
        }
    }
}

@Composable
private fun Week(data: BaraWidget.Data) {
    val m = data.model
    val bars = WeekStrip.bars(data.week, m.day, m.steps, maxOf(m.goal, 1))
    Column(modifier = GlanceModifier.fillMaxWidth()) {
        Row(modifier = GlanceModifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            Text("This week", style = TextStyle(color = C.text, fontSize = 13.sp, fontWeight = FontWeight.Medium))
            Spacer(modifier = GlanceModifier.defaultWeight())
            Text(WeekStrip.goalDaysLine(data.week, m.day, m.steps, maxOf(m.goal, 1)), style = caption(12))
        }
        Spacer(modifier = GlanceModifier.height(8.dp))
        Row(modifier = GlanceModifier.fillMaxWidth()) {
            bars.forEachIndexed { i, bar ->
                if (i > 0) Spacer(modifier = GlanceModifier.width(8.dp))
                Column(modifier = GlanceModifier.defaultWeight(), horizontalAlignment = Alignment.CenterHorizontally) {
                    Box(
                        modifier = GlanceModifier.fillMaxWidth().height(BaraTokens.WidgetSpacing.weekBarHeight.dp),
                        contentAlignment = Alignment.BottomCenter,
                    ) {
                        Box(
                            modifier = GlanceModifier
                                .fillMaxWidth()
                                .height((BaraTokens.WidgetSpacing.weekBarHeight * bar.fraction.toFloat()).dp)
                                .cornerRadius(BaraTokens.WidgetRadius.weekBar.dp)
                                .background(
                                    when (bar.kind) {
                                        WeekBar.Kind.TODAY -> C.ring
                                        WeekBar.Kind.FUTURE -> C.track
                                        WeekBar.Kind.PAST_GOAL -> C.goalBar
                                        WeekBar.Kind.PAST -> C.pastBar
                                    },
                                ),
                        ) {}
                    }
                    Spacer(modifier = GlanceModifier.height(5.dp))
                    Text(
                        bar.label,
                        style = TextStyle(
                            color = if (bar.kind == WeekBar.Kind.TODAY) C.text else C.text2,
                            fontSize = 11.sp,
                            fontWeight = if (bar.kind == WeekBar.Kind.TODAY) FontWeight.Bold else FontWeight.Medium,
                        ),
                    )
                }
            }
        }
    }
}

// ---------------------------------------------------------------------------
// Not connected: Bara waving, "Tap to connect Health Connect", no numbers

@Composable
private fun NotConnected(m: WidgetModel, copy: WidgetCopy, wide: Boolean) {
    Column(modifier = GlanceModifier.fillMaxSize().padding(BaraTokens.WidgetSpacing.smallInset.dp)) {
        Icon(R.drawable.ic_bara_paw, 18.dp, C.ring)
        Spacer(modifier = GlanceModifier.defaultWeight())
        Text(
            copy.notConnectedTitle,
            style = TextStyle(color = C.text, fontSize = if (wide) 17.sp else 14.sp, fontWeight = FontWeight.Medium),
            modifier = GlanceModifier.width(if (wide) 180.dp else 96.dp),
        )
    }
    Box(modifier = GlanceModifier.fillMaxSize().padding(end = if (wide) 18.dp else 0.dp), contentAlignment = Alignment.BottomEnd) {
        Image(ImageProvider(poseDrawable(m.pose)), null, GlanceModifier.size(if (wide) 104.dp else 72.dp))
    }
}

// ---------------------------------------------------------------------------
// Pieces

@Composable
private fun Scene(drawable: Int, light: SceneLight, modifier: GlanceModifier) {
    Box(modifier = modifier) {
        Image(ImageProvider(drawable), null, GlanceModifier.fillMaxSize(), contentScale = ContentScale.Crop)
        Image(ImageProvider(lightDrawable(light)), null, GlanceModifier.fillMaxSize(), contentScale = ContentScale.FillBounds)
    }
}

@Composable
private fun Icon(drawable: Int, size: Dp, tint: ColorProvider) {
    Image(
        provider = ImageProvider(drawable),
        contentDescription = null,
        modifier = GlanceModifier.size(size),
        colorFilter = ColorFilter.tint(tint),
    )
}

/** Steps in Nunito ExtraBold: Glance Text can't use bundled fonts, a RemoteViews TextView can. */
@Composable
private fun StepsNumber(context: Context, text: String, style: BaraTokens.TextStyle) {
    val views = RemoteViews(context.packageName, R.layout.bara_widget_steps).apply {
        setTextViewText(R.id.bara_steps, text)
        setTextViewTextSize(R.id.bara_steps, TypedValue.COMPLEX_UNIT_SP, style.sizeSp)
    }
    AndroidRemoteViews(views, GlanceModifier.height(style.lineHeightSp.dp))
}

private fun ringViews(context: Context, fraction: Double) =
    RemoteViews(context.packageName, R.layout.bara_widget_ring).apply {
        setProgressBar(R.id.bara_ring, 1000, (fraction * 1000).toInt(), false)
    }

private fun trailViews(context: Context, fraction: Double) =
    RemoteViews(context.packageName, R.layout.bara_widget_trail).apply {
        setProgressBar(R.id.bara_trail, 1000, (fraction * 1000).toInt(), false)
    }

private fun caption(size: Int) = TextStyle(color = C.text2, fontSize = size.sp, fontWeight = FontWeight.Medium)
