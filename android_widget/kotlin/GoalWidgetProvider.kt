package com.keshavgehlot.cybertrack12

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Today's goal: topics and practice problems against the daily target. Tapping opens the app. */
class GoalWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val topics = widgetData.getInt("ct_topics", 0)
        val topicsGoal = widgetData.getInt("ct_topics_goal", 1).coerceAtLeast(1)
        val problems = widgetData.getInt("ct_problems", 0)
        val problemsGoal = widgetData.getInt("ct_problems_goal", 2).coerceAtLeast(1)
        val met = widgetData.getBoolean("ct_met", false)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_goal).apply {
                setTextViewText(R.id.goal_status, context.getString(if (met) R.string.goal_met else R.string.goal_open))
                setTextViewText(R.id.goal_topics, "$topics/$topicsGoal")
                setTextViewText(R.id.goal_problems, "$problems/$problemsGoal")
                setProgressBar(R.id.goal_topics_bar, topicsGoal, topics.coerceAtMost(topicsGoal), false)
                setProgressBar(R.id.goal_problems_bar, problemsGoal, problems.coerceAtMost(problemsGoal), false)
                setOnClickPendingIntent(R.id.goal_root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
