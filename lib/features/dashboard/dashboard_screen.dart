import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../models/addiction_model.dart';
import '../addiction/addiction_screen.dart';
import '../fitness/fitness_screen.dart';
import '../mental_health/mental_health_screen.dart';
import '../ai_coach/ai_coach_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeTab(),
    const AddictionScreen(),
    const FitnessScreen(),
    const MentalHealthScreen(),
    const AICoachScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.smoke_free), label: 'Quit'),
          NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Fitness'),
          NavigationDestination(icon: Icon(Icons.psychology), label: 'Mind'),
          NavigationDestination(icon: Icon(Icons.chat_bubble), label: 'AI Coach'),
        ],
      ),
    );
  }
}

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final addictionNotifier = ref.watch(addictionLogsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, ${user?.name ?? "User"}!'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {}, // Profile logic
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStreakCard(context, addictionNotifier),
          const SizedBox(height: 16),
          _buildQuickActions(context),
          const SizedBox(height: 16),
          _buildHealthSummary(context),
        ],
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, AddictionNotifier notifier) {
    final smokingStreak = notifier.getStreak(AddictionType.smoking);
    final alcoholStreak = notifier.getStreak(AddictionType.alcohol);

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your Progress', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _streakItem(context, 'Smoking', smokingStreak, Colors.orange),
                _streakItem(context, 'Alcohol', alcoholStreak, Colors.blue),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _streakItem(BuildContext context, String label, int days, Color color) {
    return Column(
      children: [
        Text('$days', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
        Text('Days $label Free', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _actionButton(context, 'Log Craving', Icons.warning_amber, Colors.red, () {
                // Navigate to AI Coach with craving context or show dialog
              }),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _actionButton(context, 'Log Workout', Icons.add, Colors.green, () {
                // Navigate to Fitness
              }),
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionButton(BuildContext context, String label, IconData icon, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white)),
      style: ElevatedButton.styleFrom(backgroundColor: color, padding: const EdgeInsets.symmetric(vertical: 12)),
    );
  }

  Widget _buildHealthSummary(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.monitor_weight)),
        title: const Text('Weekly Fitness Insight'),
        subtitle: const Text('You burned 1,200 calories this week. Keep it up!'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {},
      ),
    );
  }
}
