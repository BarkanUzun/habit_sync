import 'package:flutter/material.dart';
import 'models/habit.dart';
import 'models/friend.dart';
import 'calendar_page.dart';
import 'add_habit_page.dart';
import 'friends_list_page.dart';
import 'feed_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Habit> habits = [
    Habit(title: 'Drink Water', category: 'Health', weeklyGoal: 7),
    Habit(title: 'Study 30 mins', category: 'Study', weeklyGoal: 5),
    Habit(title: 'Morning Exercise', category: 'Fitness', weeklyGoal: 3),
  ];

  final List<Friend> friends = [
    Friend(
      id: '1',
      name: 'Alice Johnson',
      email: 'alice@example.com',
      recentActivities: [
        FriendHabitActivity(
          habitTitle: 'Morning Run',
          category: 'Fitness',
          completed: true,
          date: DateTime.now(),
          currentStreak: 5,
        ),
        FriendHabitActivity(
          habitTitle: 'Read 20 pages',
          category: 'Mind',
          completed: true,
          date: DateTime.now(),
          currentStreak: 3,
        ),
      ],
    ),
    Friend(
      id: '2',
      name: 'Bob Smith',
      email: 'bob@example.com',
      recentActivities: [
        FriendHabitActivity(
          habitTitle: 'Meditation',
          category: 'Mind',
          completed: false,
          date: DateTime.now(),
          currentStreak: 0,
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _checkAndResetHabits();
  }

  void _checkAndResetHabits() {
    setState(() {
      for (var habit in habits) {
        habit.resetForNewDay();
      }
    });
  }

  void toggleHabit(Habit habit) {
    setState(() {
      if (habit.completedToday) {
        habit.unmarkCompleted();
      } else {
        habit.markCompleted();
      }
    });
  }

  void _addNewHabit() async {
    final newHabit = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(builder: (_) => const AddHabitPage()),
    );
    if (newHabit != null) {
      setState(() {
        habits.add(newHabit);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = habits.where((h) => h.completedToday).length;
    final totalHabits = habits.length;
    final completionRate = totalHabits > 0 ? completedCount / totalHabits : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Sync'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.feed),
            tooltip: 'Feed',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FeedPage(habits: habits, friends: friends),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.people),
            tooltip: 'Friends',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FriendsListPage(friends: friends),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Calendar',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CalendarPage(habits: habits)),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress Summary Card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade400, Colors.green.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Today\'s Progress',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$completedCount / $totalHabits',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'habits completed',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: Stack(
                        children: [
                          CircularProgressIndicator(
                            value: completionRate,
                            strokeWidth: 8,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                          Center(
                            child: Text(
                              '${(completionRate * 100).toInt()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Habits List
          Expanded(
            child: habits.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_task, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No habits yet',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Tap + to add your first habit',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: habits.length,
                    itemBuilder: (context, index) {
                      final habit = habits[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: habit.completedToday
                                  ? Colors.green.shade100
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              habit.completedToday
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: habit.completedToday
                                  ? Colors.green
                                  : Colors.grey,
                              size: 28,
                            ),
                          ),
                          title: Text(
                            habit.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              decoration: habit.completedToday
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: habit.completedToday
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                          subtitle: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  habit.category,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${habit.weeklyCompletions}/${habit.weeklyGoal} this week',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: habit.isWeeklyGoalMet
                                      ? Colors.green
                                      : Colors.grey.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (habit.streak > 0) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.local_fire_department,
                                  size: 16,
                                  color: Colors.orange,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${habit.streak}wk',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.orange,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          onTap: () => toggleHabit(habit),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
        onPressed: _addNewHabit,
      ),
    );
  }
}
