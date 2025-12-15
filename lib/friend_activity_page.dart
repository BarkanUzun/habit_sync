import 'package:flutter/material.dart';
import 'models/friend.dart';
import 'package:intl/intl.dart';

class FriendActivityPage extends StatelessWidget {
  final Friend friend;

  const FriendActivityPage({super.key, required this.friend});

  @override
  Widget build(BuildContext context) {
    final todayActivities = friend.recentActivities
        .where(
          (a) =>
              a.date.day == DateTime.now().day &&
              a.date.month == DateTime.now().month &&
              a.date.year == DateTime.now().year,
        )
        .toList();

    final olderActivities =
        friend.recentActivities
            .where(
              (a) =>
                  a.date.day != DateTime.now().day ||
                  a.date.month != DateTime.now().month ||
                  a.date.year != DateTime.now().year,
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(title: Text('${friend.name}\'s Activity')),
      body: friend.recentActivities.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No activity yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (todayActivities.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Text(
                      'Today',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                  ...todayActivities.map(
                    (activity) => _buildActivityCard(context, activity, true),
                  ),
                  const SizedBox(height: 16),
                ],
                if (olderActivities.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Text(
                      'Previous Days',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  ...olderActivities.map(
                    (activity) => _buildActivityCard(context, activity, false),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildActivityCard(
    BuildContext context,
    FriendHabitActivity activity,
    bool isToday,
  ) {
    final dateStr = isToday
        ? 'Today'
        : DateFormat('MMM d, y').format(activity.date);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(
          activity.completed
              ? Icons.check_circle
              : Icons.radio_button_unchecked,
          color: activity.completed ? Colors.green : Colors.grey,
          size: 28,
        ),
        title: Text(
          activity.habitTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${activity.category} • Streak: ${activity.currentStreak} • $dateStr',
        ),
        trailing: activity.currentStreak > 0
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      size: 16,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${activity.currentStreak}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
              )
            : null,
      ),
    );
  }
}
