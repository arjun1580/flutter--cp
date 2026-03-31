import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/app_providers.dart';
import '../../models/addiction_model.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Mood Trend', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          SizedBox(height: 200, child: _MoodChart(ref: ref)),
          const SizedBox(height: 32),
          Text('Addiction Relapses', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          SizedBox(height: 200, child: _RelapseChart(ref: ref)),
        ],
      ),
    );
  }
}

class _MoodChart extends StatelessWidget {
  final WidgetRef ref;
  const _MoodChart({required this.ref});

  @override
  Widget build(BuildContext context) {
    final moods = ref.watch(moodProvider);
    if (moods.isEmpty) return const Center(child: Text('No mood data yet'));

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: moods.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value.moodScore.toDouble());
            }).toList(),
            isCurved: true,
            color: Colors.blue,
            barWidth: 4,
            belowBarData: BarAreaData(show: true, color: Colors.blue.withOpacity(0.3)),
          ),
        ],
      ),
    );
  }
}

class _RelapseChart extends StatelessWidget {
  final WidgetRef ref;
  const _RelapseChart({required this.ref});

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(addictionLogsProvider);
    final relapseCounts = <AddictionType, int>{};
    for (var type in AddictionType.values) {
      relapseCounts[type] = logs.where((l) => l.type == type && l.relapsed).length;
    }

    return BarChart(
      BarChartData(
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < AddictionType.values.length) {
                  return Text(AddictionType.values[value.toInt()].name.substring(0, 3));
                }
                return const Text('');
              },
            ),
          ),
        ),
        barGroups: AddictionType.values.asMap().entries.map((e) {
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(toY: relapseCounts[e.value]!.toDouble(), color: Colors.red),
            ],
          );
        }).toList(),
      ),
    );
  }
}
