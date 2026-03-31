import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/addiction_model.dart';
import '../../providers/app_providers.dart';
import 'package:intl/intl.dart';

class AddictionScreen extends ConsumerWidget {
  const AddictionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quit Tracker'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Smoking'),
              Tab(text: 'Alcohol'),
              Tab(text: 'Screen Time'),
              Tab(text: 'Gaming'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            AddictionDetailView(type: AddictionType.smoking),
            AddictionDetailView(type: AddictionType.alcohol),
            AddictionDetailView(type: AddictionType.screenTime),
            AddictionDetailView(type: AddictionType.gaming),
          ],
        ),
      ),
    );
  }
}

class AddictionDetailView extends ConsumerWidget {
  final AddictionType type;
  const AddictionDetailView({required this.type, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(addictionLogsProvider).where((l) => l.type == type).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final streak = ref.watch(addictionLogsProvider.notifier).getStreak(type);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildStreakDisplay(context, streak),
        const SizedBox(height: 16),
        _buildActionButtons(context, ref),
        const SizedBox(height: 24),
        Text('Recent Logs', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ...logs.map((log) => _buildLogItem(context, log)).toList(),
      ],
    );
  }

  Widget _buildStreakDisplay(BuildContext context, int streak) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(Icons.workspace_premium, size: 64),
            Text('$streak Days', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
            const Text('Continuous Progress'),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _showAddLogDialog(context, ref, false),
            icon: const Icon(Icons.check_circle),
            label: const Text('Daily Check-in'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _showAddLogDialog(context, ref, true),
            icon: const Icon(Icons.error_outline),
            label: const Text('Log Relapse'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildLogItem(BuildContext context, AddictionLogModel log) {
    return ListTile(
      leading: Icon(
        log.relapsed ? Icons.cancel : Icons.check_circle,
        color: log.relapsed ? Colors.red : Colors.green,
      ),
      title: Text(DateFormat('EEEE, MMM d').format(log.date)),
      subtitle: Text(log.relapsed ? 'Relapsed: ${log.note ?? "No reason"}' : 'Clean Day'),
      trailing: Text('${log.quantity.toInt()} units'),
    );
  }

  void _showAddLogDialog(BuildContext context, WidgetRef ref, bool isRelapse) {
    final noteController = TextEditingController();
    final quantityController = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isRelapse ? 'Log Relapse' : 'Daily Log'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isRelapse)
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Reason for relapse'),
              ),
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(labelText: 'Quantity/Duration'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final log = AddictionLogModel(
                type: type,
                date: DateTime.now(),
                relapsed: isRelapse,
                quantity: double.tryParse(quantityController.text) ?? 0,
                note: noteController.text,
              );
              ref.read(addictionLogsProvider.notifier).addLog(log);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
