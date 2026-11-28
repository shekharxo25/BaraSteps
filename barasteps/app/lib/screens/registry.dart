// The 50 design screens, in canvas order.
import 'package:flutter/widgets.dart';

import 'a/a01_launch.dart';
import 'a/a02_welcome.dart';
import 'a/a03_meet_bara.dart';
import 'a/a04_create_account.dart';
import 'a/a05_email.dart';
import 'a/a06_verify.dart';
import 'a/a07_profile.dart';
import 'a/a08_goal.dart';
import 'a/a09_health.dart';
import 'a/a10_notifications.dart';
import 'b/b11_home.dart';
import 'b/b12_home_active.dart';
import 'b/b13_goal_complete.dart';
import 'b/b14_steps.dart';
import 'b/b15_walk.dart';
import 'b/b16_walk_paused.dart';
import 'b/b17_walk_done.dart';
import 'b/b18_activity_detail.dart';
import 'b/b19_timeline.dart';
import 'b/b20_goal_adjust.dart';
import 'c/c21_activity_overview.dart';
import 'c/c22_week.dart';
import 'c/c23_month.dart';
import 'c/c24_history.dart';
import 'c/c25_streak.dart';
import 'c/c26_milestones.dart';
import 'c/c27_records.dart';
import 'c/c28_weekly_recap.dart';
import 'c/c29_monthly_recap.dart';
import 'c/c30_insights.dart';
import 'd/d31_explore.dart';
import 'd/d32_environment.dart';
import 'd/d33_journey.dart';
import 'd/d34_unlocked.dart';
import 'd/d35_friends.dart';
import 'd/d36_character_detail.dart';
import 'd/d37_wardrobe.dart';
import 'd/d38_customize.dart';
import 'd/d39_reward.dart';
import 'd/d40_set_complete.dart';
import 'e/e41_challenges.dart';
import 'e/e42_challenge_detail.dart';
import 'e/e43_challenge_progress.dart';
import 'e/e44_challenge_done.dart';
import 'e/e45_together.dart';
import 'e/e46_premium.dart';
import 'e/e47_premium_set.dart';
import 'e/e48_profile.dart';
import 'e/e49_privacy.dart';
import 'e/e50_preferences.dart';
import 'w/gallery_screens.dart';

class ScreenEntry {
  const ScreenEntry(this.id, this.title, this.builder);
  final String id;
  final String title;
  final Widget Function({Key? key}) builder;
  String get number => id.substring(1);
  String get group => id[0];
}

const groupTitles = {
  'A': 'Onboarding',
  'B': 'Today and walking',
  'C': 'Activity and insights',
  'D': 'Explore and collection',
  'E': 'Challenges, Premium and profile',
  'W': 'Widgets',
};

/// Tab roots get a cross-fade instead of a push.
const tabRoots = {'B11', 'C21', 'D31', 'D35'};

final List<ScreenEntry> kScreens = [
  ScreenEntry('A01', 'Launch', A01Launch.new),
  ScreenEntry('A02', 'Welcome', A02Welcome.new),
  ScreenEntry('A03', 'Meet Bara', A03MeetBara.new),
  ScreenEntry('A04', 'Create account', A04CreateAccount.new),
  ScreenEntry('A05', 'Email entry', A05Email.new),
  ScreenEntry('A06', 'Verification', A06Verify.new),
  ScreenEntry('A07', 'Personal profile', A07Profile.new),
  ScreenEntry('A08', 'Walking goal', A08Goal.new),
  ScreenEntry('A09', 'Apple Health', A09Health.new),
  ScreenEntry('A10', 'All set', A10Notifications.new),
  ScreenEntry('B11', 'Today (morning)', B11Home.new),
  ScreenEntry('B12', 'Today (active progress)', B12HomeActive.new),
  ScreenEntry('B13', 'Daily goal completed', B13GoalComplete.new),
  ScreenEntry('B14', 'Step detail', B14Steps.new),
  ScreenEntry('B15', 'Walking session', B15Walk.new),
  ScreenEntry('B16', 'Walk paused', B16WalkPaused.new),
  ScreenEntry('B17', 'Walk completed', B17WalkDone.new),
  ScreenEntry('B18', 'Activity detail', B18ActivityDetail.new),
  ScreenEntry('B19', 'Daily timeline', B19Timeline.new),
  ScreenEntry('B20', 'Goal adjustment', B20GoalAdjust.new),
  ScreenEntry('C21', 'Activity overview', C21ActivityOverview.new),
  ScreenEntry('C22', 'Weekly activity', C22Week.new),
  ScreenEntry('C23', 'Monthly activity', C23Month.new),
  ScreenEntry('C24', 'Activity history', C24History.new),
  ScreenEntry('C25', 'Streak', C25Streak.new),
  ScreenEntry('C26', 'Milestones', C26Milestones.new),
  ScreenEntry('C27', 'Personal records', C27Records.new),
  ScreenEntry('C28', 'Weekly recap', C28WeeklyRecap.new),
  ScreenEntry('C29', 'Monthly recap', C29MonthlyRecap.new),
  ScreenEntry('C30', 'Insights', C30Insights.new),
  ScreenEntry('D31', 'Explore', D31Explore.new),
  ScreenEntry('D32', 'Environment detail', D32Environment.new),
  ScreenEntry('D33', 'Active journey', D33Journey.new),
  ScreenEntry('D34', 'New place reached', D34Unlocked.new),
  ScreenEntry('D35', 'Character collection', D35Friends.new),
  ScreenEntry('D36', 'Character detail', D36CharacterDetail.new),
  ScreenEntry('D37', 'Outfit collection', D37Wardrobe.new),
  ScreenEntry('D38', 'Customization', D38Customize.new),
  ScreenEntry('D39', 'Reward reveal', D39Reward.new),
  ScreenEntry('D40', 'Collection complete', D40SetComplete.new),
  ScreenEntry('E41', 'Challenges', E41Challenges.new),
  ScreenEntry('E42', 'Challenge detail', E42ChallengeDetail.new),
  ScreenEntry('E43', 'Challenge progress', E43ChallengeProgress.new),
  ScreenEntry('E44', 'Challenge completed', E44ChallengeDone.new),
  ScreenEntry('E45', 'Friends and shared challenge', E45Together.new),
  ScreenEntry('E46', 'BaraSteps Premium', E46Premium.new),
  ScreenEntry('E47', 'Premium customization', E47PremiumSet.new),
  ScreenEntry('E48', 'Profile and settings', E48Profile.new),
  ScreenEntry('E49', 'Health, privacy and permissions', E49Privacy.new),
  ScreenEntry('E50', 'Notifications and preferences', E50Preferences.new),
  ScreenEntry('W01', 'Home Screen widgets', W01HomeWidgets.new),
  ScreenEntry('W02', 'Lock Screen and Live Activity', W02LockScreen.new),
  ScreenEntry('W03', 'StandBy and Android', W03StandByAndroid.new),
];

ScreenEntry? screenById(String id) {
  for (final s in kScreens) {
    if (s.id == id) return s;
  }
  return null;
}
