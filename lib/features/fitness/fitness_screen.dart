import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/workout_model.dart';
import '../../providers/app_providers.dart';
import 'package:intl/intl.dart';

class FitnessScreen extends ConsumerWidget {
  const FitnessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workouts = ref.watch(workoutProvider);
    final user = ref.watch(userProvider);
    final bmi = user != null ? user.weight / ((user.age * 0.5) * (user.age * 0.5)) : 0.0; // Simple placeholder BMI calc

    return Scaffold(
      appBar: AppBar(title: const Text('Fitness Tracker')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildBMICard(context, bmi),
          const SizedBox(height: 16),
          _buildActivitySummary(context),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Workouts', style: Theme.of(context).textTheme.titleLarge),
              TextButton(
                onPressed: () => _showAddWorkoutDialog(context, ref),
                child: const Text('Add Workout'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (workouts.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No workouts logged yet.')))
          else
            ...workouts.map((w) => _buildWorkoutItem(context, w)).toList(),
        ],
      ),
    );
  }

  Widget _buildBMICard(BuildContext context, double bmi) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Your BMI', style: Theme.of(context).textTheme.titleMedium),
            Text(bmi.toStringAsFixed(1), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const Text('Healthy Range: 18.5 - 24.9'),
          ],
        ),
      ),
    );
  }

  Widget _buildActivitySummary(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _ActivityItem(label: 'Steps', value: '6,432', icon: Icons.directions_walk, color: Colors.blue),
            _ActivityItem(label: 'Calories', value: '450', icon: Icons.local_fire_department, color: Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutItem(BuildContext context, WorkoutModel workout) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.fitness_center)),
        title: Text(workout.exerciseName),
        subtitle: Text('${workout.sets} sets x ${workout.reps} reps • ${workout.durationMinutes} mins'),
        trailing: Text(DateFormat('MMM d').format(workout.date)),
      ),
    );
  }

  void _showAddWorkoutDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final setsController = TextEditingController();
    final repsController = TextEditingController();
    final durationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Workout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Exercise Name')),
            Row(
              children: [
                Expanded(child: TextField(controller: setsController, decoration: const InputDecoration(labelText: 'Sets'), keyboardType: TextInputType.number)),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: repsController, decoration: const InputDecoration(labelText: 'Reps'), keyboardType: TextInputType.number)),
              ],
            ),
            TextField(controller: durationController, decoration: const InputDecoration(labelText: 'Duration (mins)'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final workout = WorkoutModel(
                exerciseName: nameController.text,
                sets: int.tryParse(setsController.text) ?? 0,
                reps: int.tryParse(repsController.text) ?? 0,
                durationMinutes: int.tryParse(durationController.text) ?? 0,
                date: DateTime.now(),
              );
              ref.read(workoutProvider.notifier).addWorkout(workout);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _ActivityItem({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
