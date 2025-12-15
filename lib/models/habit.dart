class Habit {
  final String title;
  final String category;
  final int weeklyGoal; // How many times per week (e.g., 5, 7)
  bool completedToday;
  int streak; // Current streak in weeks
  DateTime lastCompletedDate;
  List<DateTime> completionsThisWeek; // Track completions in current week
  int totalCompletions; // Total all-time completions
  DateTime createdDate;

  Habit({
    required this.title,
    required this.category,
    this.weeklyGoal = 7, // Default to daily
    this.completedToday = false,
    this.streak = 0,
    DateTime? lastCompletedDate,
    List<DateTime>? completionsThisWeek,
    this.totalCompletions = 0,
    DateTime? createdDate,
  }) : lastCompletedDate = lastCompletedDate ?? DateTime.now(),
       completionsThisWeek = completionsThisWeek ?? [],
       createdDate = createdDate ?? DateTime.now();

  // Get Monday of current week
  static DateTime getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  // Check if habit needs daily reset
  bool needsDailyReset() {
    final now = DateTime.now();
    final lastDate = lastCompletedDate;
    return now.year != lastDate.year ||
        now.month != lastDate.month ||
        now.day != lastDate.day;
  }

  // Check if we're in a new week
  bool isNewWeek() {
    if (completionsThisWeek.isEmpty) return false;
    final now = DateTime.now();
    final weekStart = getWeekStart(now);
    return completionsThisWeek.any((date) => date.isBefore(weekStart));
  }

  // Get completions count for current week
  int get weeklyCompletions {
    final now = DateTime.now();
    final weekStart = getWeekStart(now);
    final weekEnd = weekStart.add(const Duration(days: 7));
    return completionsThisWeek
        .where((date) => !date.isBefore(weekStart) && date.isBefore(weekEnd))
        .length;
  }

  // Check if weekly goal is met
  bool get isWeeklyGoalMet => weeklyCompletions >= weeklyGoal;

  // Reset for new day
  void resetForNewDay() {
    if (needsDailyReset()) {
      completedToday = false;

      // Check if new week - update streak
      if (isNewWeek()) {
        final previousWeekCount = completionsThisWeek.length;
        if (previousWeekCount >= weeklyGoal) {
          streak += 1; // Goal met, increment streak
        } else {
          streak = 0; // Goal not met, reset streak
        }
        // Clear old completions
        completionsThisWeek.clear();
      }
    }
  }

  // Mark completion
  void markCompleted() {
    if (!completedToday) {
      completedToday = true;
      final today = DateTime.now();
      lastCompletedDate = today;
      totalCompletions += 1;

      // Add to this week's completions if not already there
      final todayDate = DateTime(today.year, today.month, today.day);
      if (!completionsThisWeek.any(
        (d) =>
            d.year == todayDate.year &&
            d.month == todayDate.month &&
            d.day == todayDate.day,
      )) {
        completionsThisWeek.add(todayDate);
      }
    }
  }

  // Unmark completion
  void unmarkCompleted() {
    if (completedToday) {
      completedToday = false;
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      completionsThisWeek.removeWhere(
        (d) =>
            d.year == todayDate.year &&
            d.month == todayDate.month &&
            d.day == todayDate.day,
      );
      totalCompletions -= 1;
      if (totalCompletions < 0) totalCompletions = 0;
    }
  }

  // Get completion rate percentage
  double get completionRate {
    final daysSinceCreation = DateTime.now().difference(createdDate).inDays + 1;
    final expectedCompletions = (daysSinceCreation / 7 * weeklyGoal).ceil();
    if (expectedCompletions == 0) return 0.0;
    return (totalCompletions / expectedCompletions).clamp(0.0, 1.0);
  }
}
