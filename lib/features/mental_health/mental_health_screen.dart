import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/mood_log_model.dart';
import '../../models/journal_model.dart';
import '../../providers/app_providers.dart';
import 'package:intl/intl.dart';

class MentalHealthScreen extends ConsumerWidget {
  const MentalHealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moods = ref.watch(moodProvider);
    final journals = ref.watch(journalProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mental Health'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.mood), text: 'Mood'),
              Tab(icon: Icon(Icons.book), text: 'Journal'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _MoodTabView(moods: moods),
            _JournalTabView(journals: journals),
          ],
        ),
      ),
    );
  }
}

class _MoodTabView extends ConsumerWidget {
  final List<MoodLogModel> moods;
  const _MoodTabView({required this.moods});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text('How are you feeling today?', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(5, (index) {
                    final score = index + 1;
                    return InkWell(
                      onTap: () => _logMood(context, ref, score),
                      child: Column(
                        children: [
                          _getMoodIcon(score, size: 40),
                          Text('$score'),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Mood History', style: Theme.of(context).textTheme.titleMedium),
        ...moods.reversed.map((mood) => ListTile(
          leading: _getMoodIcon(mood.moodScore),
          title: Text(DateFormat('MMM d, h:mm a').format(mood.date)),
          subtitle: mood.note != null ? Text(mood.note!) : null,
        )),
      ],
    );
  }

  Widget _getMoodIcon(int score, {double size = 24}) {
    final icons = [
      Icons.sentiment_very_dissatisfied,
      Icons.sentiment_dissatisfied,
      Icons.sentiment_neutral,
      Icons.sentiment_satisfied,
      Icons.sentiment_very_satisfied,
    ];
    final colors = [Colors.red, Colors.orange, Colors.amber, Colors.lightGreen, Colors.green];
    return Icon(icons[score - 1], color: colors[score - 1], size: size);
  }

  void _logMood(BuildContext context, WidgetRef ref, int score) {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Note (Optional)'),
        content: TextField(controller: noteController, decoration: const InputDecoration(hintText: 'What\'s on your mind?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(moodProvider.notifier).addMood(MoodLogModel(
                moodScore: score,
                date: DateTime.now(),
                note: noteController.text,
              ));
              Navigator.pop(context);
            },
            child: const Text('Log'),
          ),
        ],
      ),
    );
  }
}

class _JournalTabView extends ConsumerWidget {
  final List<JournalModel> journals;
  const _JournalTabView({required this.journals});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showJournalDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: journals.length,
        itemBuilder: (context, index) {
          final entry = journals.reversed.toList()[index];
          return Card(
            child: ListTile(
              title: Text(entry.title ?? 'Untitled'),
              subtitle: Text(entry.content, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: Text(DateFormat('MMM d').format(entry.date)),
              onTap: () => _showEntryDetail(context, entry),
            ),
          );
        },
      ),
    );
  }

  void _showJournalDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Journal Entry'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(hintText: 'Title')),
            TextField(controller: contentController, decoration: const InputDecoration(hintText: 'Content'), maxLines: 5),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(journalProvider.notifier).addEntry(JournalModel(
                title: titleController.text,
                content: contentController.text,
                date: DateTime.now(),
              ));
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEntryDetail(BuildContext context, JournalModel entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(entry.title ?? 'Untitled'),
        content: SingleChildScrollView(child: Text(entry.content)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}
