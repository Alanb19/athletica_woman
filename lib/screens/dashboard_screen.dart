import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/training_data.dart';
import '../models/exercise.dart';
import '../services/storage_service.dart';
import 'block_screen.dart';
import 'progress_screen.dart';
import 'recovery_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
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

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() {});
  }

  Future<void> _setReadiness(int v) async {
    await _store!.setReadiness(DateTime.now(), v);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_store == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final now = DateTime.now();
    final today = blockOfDay(now.weekday);
    final todayStats = _store!.todayBlockProgress(today, now);
    final weekStats = _store!.weekStats(now);
    final readiness = _store!.getReadiness(now) ?? 7;
    final dateLabel = DateFormat("EEEE d 'de' MMMM", 'es').format(now);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              const SizedBox(height: 10),
              const Text(
                'Athletica Woman',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Wellness · Strength · Posture',
                style: TextStyle(color: Colors.grey[400], fontSize: 14),
              ),
              const SizedBox(height: 6),
              Text(
                dateLabel,
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
              const SizedBox(height: 24),

              _TodayCard(
                block: today,
                done: todayStats.done,
                total: todayStats.total,
                onTap: () => _open(
                  today.id == 'recovery'
                      ? const RecoveryScreen()
                      : BlockScreen(block: today),
                ),
              ),
              const SizedBox(height: 16),

              _WeekCard(
                done: weekStats.done,
                total: weekStats.total,
                activeDays: weekStats.activeDays,
              ),
              const SizedBox(height: 16),

              _ReadinessCard(value: readiness, onChanged: _setReadiness),
              const SizedBox(height: 24),

              const Text(
                'Bloques',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              for (final WorkoutBlock b in allBlocks)
                _BlockTile(
                  block: b,
                  onTap: () => _open(
                    b.id == 'recovery'
                        ? const RecoveryScreen()
                        : BlockScreen(block: b),
                  ),
                ),

              const SizedBox(height: 8),
              _NavTile(
                title: 'Progress',
                subtitle: 'Métricas semanales',
                icon: Icons.show_chart,
                color: Colors.greenAccent,
                onTap: () => _open(const ProgressScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.block,
    required this.done,
    required this.total,
    required this.onTap,
  });
  final WorkoutBlock block;
  final int done;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : done / total;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Card(
        color: block.color.withValues(alpha: 0.22),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: block.color,
                    child: Icon(block.icon, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hoy: ${block.name}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          block.subtitle,
                          style: TextStyle(color: Colors.grey[300]),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation(block.color),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$done de $total ejercicios',
                style: TextStyle(color: Colors.grey[300], fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.done,
    required this.total,
    required this.activeDays,
  });
  final int done;
  final int total;
  final int activeDays;

  String _loadLabel() {
    if (done == 0) return '—';
    if (done < 8) return 'Baja';
    if (done < 18) return 'Media';
    if (done < 30) return 'Alta';
    return 'Muy alta';
  }

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : ((done / total) * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Esta semana',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Metric(label: 'Días activos', value: '$activeDays/7'),
                _Metric(label: 'Ejercicios', value: '$done'),
                _Metric(label: 'Adherencia', value: '$pct%'),
                _Metric(label: 'Carga', value: _loadLabel()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 11)),
      ],
    );
  }
}

class _ReadinessCard extends StatelessWidget {
  const _ReadinessCard({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  Color _color() {
    if (value <= 3) return Colors.redAccent;
    if (value <= 6) return Colors.orangeAccent;
    return Colors.greenAccent;
  }

  String _label() {
    if (value <= 3) return 'Bajo — descansa';
    if (value <= 6) return 'Medio';
    return 'Listo para entrenar';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Readiness',
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  '$value/10',
                  style: TextStyle(
                    color: _color(),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Slider(
              value: value.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: _color(),
              label: '$value',
              onChanged: (v) => onChanged(v.round()),
            ),
            Text(_label(), style: TextStyle(color: Colors.grey[400])),
          ],
        ),
      ),
    );
  }
}

class _BlockTile extends StatelessWidget {
  const _BlockTile({required this.block, required this.onTap});
  final WorkoutBlock block;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: block.color,
          child: Icon(block.icon, color: Colors.white),
        ),
        title: Text(
          block.name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(block.subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
