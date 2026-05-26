import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/training_data.dart';
import '../models/exercise.dart';
import '../services/storage_service.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  StorageService? _store;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final s = await StorageService.create();
    if (!mounted) return;
    setState(() => _store = s);
  }

  @override
  Widget build(BuildContext context) {
    if (_store == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final week = _store!.weekStats(now);
    final pct = week.total == 0 ? 0 : ((week.done / week.total) * 100).round();
    final wellness = _store!.weekWellnessAverages(now);

    // Per-block totals across the week.
    final perBlock = <WorkoutBlock, int>{};
    for (final b in allBlocks) {
      int n = 0;
      for (int i = 0; i < 7; i++) {
        final d = DateTime(monday.year, monday.month, monday.day + i);
        n += _store!
            .getDone(b.id, d)
            .where((id) => b.exercises.any((e) => e.id == id))
            .length;
      }
      perBlock[b] = n;
    }

    // Per-day exercises this week (for bar chart).
    final perDay = <int>[];
    for (int i = 0; i < 7; i++) {
      final d = DateTime(monday.year, monday.month, monday.day + i);
      int n = 0;
      for (final b in allBlocks) {
        n += _store!
            .getDone(b.id, d)
            .where((id) => b.exercises.any((e) => e.id == id))
            .length;
      }
      perDay.add(n);
    }
    final maxDay = perDay.fold<int>(0, (m, v) => v > m ? v : m);
    final dayLabels = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    final todayWd = now.weekday;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Semana del ${DateFormat('d MMM', 'es').format(monday)}',
              style: TextStyle(color: Colors.grey[400]),
            ),
            const SizedBox(height: 16),

            // Adherence
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Adherencia semanal',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: pct / 100,
                        minHeight: 10,
                        valueColor: const AlwaysStoppedAnimation(
                          Colors.pinkAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${week.done}/${week.total} ejercicios · '
                      '${week.activeDays}/7 días activos',
                      style: TextStyle(color: Colors.grey[400], fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bar chart per day
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ejercicios por día',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 140,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (int i = 0; i < 7; i++)
                            Expanded(
                              child: _Bar(
                                value: perDay[i],
                                max: maxDay,
                                label: dayLabels[i],
                                isToday: (i + 1) == todayWd,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Wellness averages
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bienestar (promedio semanal)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _Wellness(
                          icon: Icons.bedtime,
                          label: 'Sueño',
                          value: wellness.sleep == null
                              ? '—'
                              : '${wellness.sleep!.toStringAsFixed(1)}h',
                          color: Colors.lightBlueAccent,
                        ),
                        _Wellness(
                          icon: Icons.bolt,
                          label: 'Energía',
                          value: wellness.energy == null
                              ? '—'
                              : wellness.energy!.toStringAsFixed(1),
                          color: Colors.greenAccent,
                        ),
                        _Wellness(
                          icon: Icons.psychology,
                          label: 'Estrés',
                          value: wellness.stress == null
                              ? '—'
                              : wellness.stress!.toStringAsFixed(1),
                          color: Colors.orangeAccent,
                        ),
                        _Wellness(
                          icon: Icons.directions_walk,
                          label: 'Pasos',
                          value: wellness.steps == null
                              ? '—'
                              : wellness.steps!.round().toString(),
                          color: Colors.pinkAccent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Los datos se rellenan desde Recovery.',
                      style: TextStyle(color: Colors.grey[500], fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Per-block
            const Text(
              'Por bloque',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            for (final entry in perBlock.entries)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: entry.key.color,
                    child: Icon(entry.key.icon, color: Colors.white),
                  ),
                  title: Text(entry.key.name),
                  trailing: Text(
                    '${entry.value}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.value,
    required this.max,
    required this.label,
    required this.isToday,
  });
  final int value;
  final int max;
  final String label;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final h = max == 0 ? 0.0 : (value / max) * 110;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            value == 0 ? '' : '$value',
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          ),
          const SizedBox(height: 2),
          Container(
            height: h < 4 ? 4 : h,
            decoration: BoxDecoration(
              color: isToday ? Colors.pinkAccent : Colors.pink.shade900,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isToday ? Colors.pinkAccent : Colors.grey[400],
              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _Wellness extends StatelessWidget {
  const _Wellness({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 11)),
      ],
    );
  }
}
