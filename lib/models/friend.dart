class Friend {
  final String id;
  final String name;
  final String email;
  final List<FriendHabitActivity> recentActivities;

  Friend({
    required this.id,
    required this.name,
    required this.email,
    this.recentActivities = const [],
  });
}

class FriendHabitActivity {
  final String habitTitle;
  final String category;
  final bool completed;
  final DateTime date;
  final int currentStreak;

  FriendHabitActivity({
    required this.habitTitle,
    required this.category,
    required this.completed,
    required this.date,
    required this.currentStreak,
  });
}
