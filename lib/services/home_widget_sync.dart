import 'package:home_widget/home_widget.dart';

import '../data/workspace_store.dart';
import 'daily_goal.dart';

/// Pushes today's goal progress to the home-screen widget
/// (android_widget/GoalWidgetProvider.kt, copied in by CI).
class HomeWidgetSync {
  static const provider = 'com.keshavgehlot.cybertrack12.GoalWidgetProvider';
  static String _last = '';

  static Future<void> push(WorkspaceStore store) async {
    try {
      final goal = await DailyGoal.load();
      final p = todayProgress(store);
      final key = '${p.topics}/${goal.topics} ${p.problems}/${goal.problems}';
      if (key == _last) return;
      _last = key;
      await HomeWidget.saveWidgetData<int>('ct_topics', p.topics);
      await HomeWidget.saveWidgetData<int>('ct_topics_goal', goal.topics);
      await HomeWidget.saveWidgetData<int>('ct_problems', p.problems);
      await HomeWidget.saveWidgetData<int>('ct_problems_goal', goal.problems);
      await HomeWidget.saveWidgetData<bool>('ct_met', p.met(goal));
      await HomeWidget.updateWidget(qualifiedAndroidName: provider);
    } catch (_) {
      // ponytail: no widget host (tests, desktop) is fine; the widget just keeps its last numbers.
    }
  }
}
