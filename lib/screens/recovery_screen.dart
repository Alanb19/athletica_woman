import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/training_data.dart';
import '../models/exercise.dart';
import '../services/storage_service.dart';

class RecoveryScreen extends StatefulWidget {
  const RecoveryScreen({super.key});

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  late DateTime _date;
  StorageService? _store;
  Set<String> _done = {};
  double _sleep = 7.0;
  int _energy = 6;
  int _stress = 4;
  final TextEditingController _stepsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _date = DateTime.now();
    _init();
  }

  @override
  void dispose() {
    _stepsCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final s = await StorageService.create();
    if (!mounted) return;
    setState(() {
      _store = s;
      _done = s.getDone(recoveryBlock.id, _date);
      _sleep = s.getSleep(_date) ?? 7.0;
      _energy = s.getEnergy(_date) ?? 6;
      _stress = s.getStress(_date) ?? 4;
      final steps = s.getSteps(_date);
      if (steps != null) _stepsCtrl.text = steps.toString();
    });
  }

  Future<void> _toggle(String id, bool? value) async {
    final v = value ?? false;
    setState(() {
      if (v) {
        _done.add(id);
      } else {
        _done.remove(id);
      }
    });
    await _store?.toggleDone(recoveryBlock.id, _date, id, v);
  }

  Future<void> _openVideo(String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo abrir: $url')),
      );
    }
  }

  Future<void> _saveSleep(double v) async {
    setState(() => _sleep = v);
    await _store?.setSleep(_date, v);
  }

  Future<void> _saveEnergy(int v) async {
    setState(() => _energy = v);
    await _store?.setEnergy(_date, v);
  }

  Future<void> _saveStress(int v) async {
    setState(() => _stress = v);
    await _store?.setStress(_date, v);
  }

  Future<void> _saveSteps(String raw) async {
    final n = int.tryParse(raw.replaceAll('.', '').replaceAll(',', ''));
    if (n == null) return;
    await _store?.setSteps(_date, n);
  }

  Color _stressColor() {
    if (_stress <= 3) return Colors.greenAccent;
    if (_stress <= 6) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  Color _energyColor() {
    if (_energy <= 3) return Colors.redAccent;
    if (_energy <= 6) return Colors.orangeAccent;
    return Colors.greenAccent;
  }

  @override
  Widget build(BuildContext context) {
    if (_store == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final dateLabel = DateFormat("EEEE d 'de' MMMM", 'es').format(_date);
    final total = recoveryBlock.exercises.length;
    final done = _done
        .where((id) => recoveryBlock.exercises.any((e) => e.id == id))
        .length;
    final progress = total == 0 ? 0.0 : done / total;

    return Scaffold(
      appBar: AppBar(title: const Text('Recovery & Wellness')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(dateLabel, style: TextStyle(color: Colors.grey[400])),
            const SizedBox(height: 16),

            // ── Wellness inputs ──
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cómo te sientes hoy',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),

                    _Label(text: 'Horas de sueño', value: '${_sleep.toStringAsFixed(1)} h'),
                    Slider(
                      value: _sleep,
                      min: 0,
                      max: 12,
                      divisions: 24,
                      activeColor: Colors.lightBlueAccent,
                      label: '${_sleep.toStringAsFixed(1)} h',
                      onChanged: _saveSleep,
                    ),

                    const SizedBox(height: 6),
                    _Label(text: 'Energía', value: '$_energy/10', color: _energyColor()),
                    Slider(
                      value: _energy.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      activeColor: _energyColor(),
                      label: '$_energy',
                      onChanged: (v) => _saveEnergy(v.round()),
                    ),

                    const SizedBox(height: 6),
                    _Label(text: 'Estrés', value: '$_stress/10', color: _stressColor()),
                    Slider(
                      value: _stress.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      activeColor: _stressColor(),
                      label: '$_stress',
                      onChanged: (v) => _saveStress(v.round()),
                    ),

                    const SizedBox(height: 10),
                    const Text('Pasos del día', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _stepsCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: _saveSteps,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.directions_walk),
                        hintText: 'ej. 8200',
                        filled: true,
                        fillColor: Colors.white10,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Movilidad / recovery activo ──
            Card(
              color: Colors.redAccent.withValues(alpha: 0.18),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.spa, color: Colors.redAccent),
                        const SizedBox(width: 10),
                        const Text(
                          'Movilidad y respiración',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text('$done/$total',
                            style: TextStyle(color: Colors.grey[300])),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        valueColor:
                            const AlwaysStoppedAnimation(Colors.redAccent),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            ...recoveryBlock.exercises.map((Exercise ex) {
              final isDone = _done.contains(ex.id);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Checkbox(
                        value: isDone,
                        onChanged: (v) => _toggle(ex.id, v),
                        activeColor: Colors.redAccent,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ex.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isDone
                                    ? Colors.grey[500]
                                    : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              ex.duration,
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.play_circle_fill,
                          color: Colors.redAccent,
                          size: 32,
                        ),
                        onPressed: () => _openVideo(ex.videoUrl),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.value, this.color});
  final String text;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(text, style: const TextStyle(color: Colors.white70)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: color ?? Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
