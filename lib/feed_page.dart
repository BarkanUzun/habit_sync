import 'package:flutter/material.dart';
import 'models/habit.dart';
import 'models/friend.dart';

class FeedPage extends StatelessWidget {
  final List<Habit> habits;
  final List<Friend> friends;

  const FeedPage({super.key, required this.habits, required this.friends});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feed')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Impressive Stats Section
          _buildStatsSection(),
          const SizedBox(height: 24),

          // Today's Activity Section
          _buildSectionHeader('Your Activity Today', Icons.today),
          const SizedBox(height: 12),
          _buildTodayActivity(),
          const SizedBox(height: 24),

          // Friends Activity Section
          _buildSectionHeader('Friends Activity', Icons.people),
          const SizedBox(height: 12),
          _buildFriendsActivity(),
          const SizedBox(height: 24),

          // Milestones Section
          _buildSectionHeader('Your Milestones', Icons.emoji_events),
          const SizedBox(height: 12),
          _buildMilestones(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.green, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    final totalCompletions = habits.fold<int>(
      0,
      (sum, h) => sum + h.totalCompletions,
    );
    final completedToday = habits.where((h) => h.completedToday).length;
    final longestStreak = habits.isEmpty
        ? 0
        : habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b);

    // Calculate stats for different periods
    final stats30Days = _calculatePeriodStats(30);
    final stats60Days = _calculatePeriodStats(60);
    final statsYear = _calculatePeriodStats(365);

    return Column(
      children: [
        // Quick Stats Row
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Today',
                '$completedToday',
                Icons.check_circle,
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Total',
                '$totalCompletions',
                Icons.star,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Best Streak',
                '$longestStreak wk${longestStreak != 1 ? 's' : ''}',
                Icons.local_fire_department,
                Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Period Stats
        _buildPeriodStatsCard('Last 30 Days', stats30Days, Colors.blue),
        const SizedBox(height: 12),
        _buildPeriodStatsCard('Last 60 Days', stats60Days, Colors.purple),
        const SizedBox(height: 12),
        _buildPeriodStatsCard('This Year', statsYear, Colors.teal),
      ],
    );
  }

  Map<String, dynamic> _calculatePeriodStats(int days) {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));

    int completionsInPeriod = 0;
    int possibleCompletions = 0;

    for (var habit in habits) {
      if (habit.createdDate.isBefore(startDate)) {
        // Habit existed for full period
        possibleCompletions += (days / 7 * habit.weeklyGoal).ceil();
      } else {
        // Habit created during period
        final daysActive = now.difference(habit.createdDate).inDays + 1;
        possibleCompletions += (daysActive / 7 * habit.weeklyGoal).ceil();
      }

      // Count completions (approximation based on total)
      final habitAge = now.difference(habit.createdDate).inDays + 1;
      final avgPerDay = habit.totalCompletions / habitAge;
      completionsInPeriod += (avgPerDay * days.clamp(0, habitAge)).round();
    }

    final rate = possibleCompletions > 0
        ? (completionsInPeriod / possibleCompletions * 100).clamp(0, 100)
        : 0.0;

    return {
      'completions': completionsInPeriod,
      'possible': possibleCompletions,
      'rate': rate,
    };
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodStatsCard(
    String period,
    Map<String, dynamic> stats,
    Color color,
  ) {
    final completions = stats['completions'];
    final possible = stats['possible'];
    final rate = stats['rate'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.7), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  period,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$completions / $possible completed',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Text(
              '${rate.toInt()}%',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayActivity() {
    final completedHabits = habits.where((h) => h.completedToday).toList();
    final pendingHabits = habits.where((h) => !h.completedToday).toList();

    if (habits.isEmpty) {
      return _buildEmptyState('No habits yet', Icons.inbox_outlined);
    }

    return Column(
      children: [
        if (completedHabits.isNotEmpty) ...[
          ...completedHabits.map(
            (habit) => _buildActivityCard(
              habit.title,
              habit.category,
              '✓ Completed • ${habit.weeklyCompletions}/${habit.weeklyGoal} this week',
              Icons.check_circle,
              Colors.green,
              true,
            ),
          ),
        ],
        if (pendingHabits.isNotEmpty) ...[
          ...pendingHabits.map(
            (habit) => _buildActivityCard(
              habit.title,
              habit.category,
              'Pending • ${habit.weeklyCompletions}/${habit.weeklyGoal} this week',
              Icons.radio_button_unchecked,
              Colors.grey,
              false,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFriendsActivity() {
    final todayActivities = <Widget>[];

    for (var friend in friends) {
      final activities = friend.recentActivities.where((a) {
        final now = DateTime.now();
        return a.date.year == now.year &&
            a.date.month == now.month &&
            a.date.day == now.day;
      }).toList();

      if (activities.isNotEmpty) {
        for (var activity in activities) {
          todayActivities.add(_buildFriendActivityCard(friend, activity));
        }
      }
    }

    if (todayActivities.isEmpty) {
      return _buildEmptyState('No friend activity today', Icons.people_outline);
    }

    return Column(children: todayActivities);
  }

  Widget _buildFriendActivityCard(Friend friend, FriendHabitActivity activity) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Text(
            friend.name[0].toUpperCase(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ),
        title: Text(
          '${friend.name} ${activity.completed ? 'completed' : 'logged'} "${activity.habitTitle}"',
          style: const TextStyle(fontSize: 14),
        ),
        subtitle: Text(
          '${activity.category} • ${activity.currentStreak} week streak',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Icon(
          activity.completed ? Icons.check_circle : Icons.circle_outlined,
          color: activity.completed ? Colors.green : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildActivityCard(
    String title,
    String category,
    String subtitle,
    IconData icon,
    Color color,
    bool completed,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: color, size: 28),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: completed ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            category,
            style: TextStyle(
              fontSize: 11,
              color: Colors.blue.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMilestones() {
    final milestones = <Widget>[];

    // Check for various milestones
    for (var habit in habits) {
      if (habit.totalCompletions >= 100) {
        milestones.add(
          _buildMilestoneCard(
            '🎉 Century Club',
            '${habit.title}: ${habit.totalCompletions} completions!',
            Colors.purple,
          ),
        );
      }
      if (habit.streak >= 4) {
        milestones.add(
          _buildMilestoneCard(
            '🔥 On Fire',
            '${habit.title}: ${habit.streak} week streak!',
            Colors.orange,
          ),
        );
      }
      if (habit.completionRate >= 0.9) {
        milestones.add(
          _buildMilestoneCard(
            '⭐ Consistency Star',
            '${habit.title}: ${(habit.completionRate * 100).toInt()}% completion rate!',
            Colors.amber,
          ),
        );
      }
    }

    if (milestones.isEmpty) {
      return _buildEmptyState(
        'Keep going to unlock milestones!',
        Icons.emoji_events_outlined,
      );
    }

    return Column(children: milestones);
  }

  Widget _buildMilestoneCard(String title, String description, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: color.withOpacity(0.1),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.emoji_events, color: color),
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
        subtitle: Text(description),
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
