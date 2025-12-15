import 'package:flutter/material.dart';
import 'models/friend.dart';
import 'friend_activity_page.dart';

class FriendsListPage extends StatelessWidget {
  final List<Friend> friends;

  const FriendsListPage({super.key, required this.friends});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Add friend feature coming soon!'),
                ),
              );
            },
          ),
        ],
      ),
      body: friends.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No friends yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add friends to see their habit progress',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: friends.length,
              itemBuilder: (context, index) {
                final friend = friends[index];
                final todayActivities = friend.recentActivities
                    .where(
                      (a) =>
                          a.date.day == DateTime.now().day &&
                          a.date.month == DateTime.now().month &&
                          a.date.year == DateTime.now().year,
                    )
                    .toList();
                final completedToday = todayActivities
                    .where((a) => a.completed)
                    .length;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: Text(
                        friend.name.isNotEmpty
                            ? friend.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                    title: Text(
                      friend.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      completedToday > 0
                          ? '$completedToday habit${completedToday > 1 ? 's' : ''} completed today'
                          : 'No activity today',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FriendActivityPage(friend: friend),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
