import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/exercise.dart';
import '../services/storage_service.dart';

class BlockScreen extends StatefulWidget {
  const BlockScreen({super.key, required this.block, this.date});

  final WorkoutBlock block;
  final DateTime? date;

  @override
  State<BlockScreen> createState() => _BlockScreenState();
}

class _BlockScreenState extends State<BlockScreen> {
  late DateTime _date;
  StorageService? _store;
  Set<String> _done = {};

  @override
  void initState() {
    super.initState();
    _date = widget.date ?? DateTime.now();
    _init();
  }

  Future<void> _init() async {
    final s = await StorageService.create();
    if (!mounted) return;
    setState(() {
      _store = s;
      _done = s.getDone(widget.block.id, _date);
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
    await _store?.toggleDone(widget.block.id, _date, id, v);
  }

  Future<void> _resetAll() async {
    setState(_done.clear);
    await _store?.setDone(widget.block.id, _date, _done);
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

  @override
  Widget build(BuildContext context) {
    if (_store == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final block = widget.block;
    final total = block.exercises.length;
    final done =
        _done.where((id) => block.exercises.any((e) => e.id == id)).length;
    final progress = total == 0 ? 0.0 : done / total;
    final dateLabel = DateFormat("EEEE d 'de' MMMM", 'es').format(_date);

    return Scaffold(
      appBar: AppBar(
        title: Text(block.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reiniciar',
            onPressed: _resetAll,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                color: block.color.withValues(alpha: 0.18),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: block.color,
                            child: Icon(block.icon, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  block.subtitle,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  dateLabel,
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          valueColor: AlwaysStoppedAnimation(block.color),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$done de $total ejercicios',
                        style: TextStyle(
                          color: Colors.grey[300],
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: block.exercises.length,
                  itemBuilder: (context, i) {
                    final Exercise ex = block.exercises[i];
                    final isDone = _done.contains(ex.id);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Checkbox(
                              value: isDone,
                              onChanged: (v) => _toggle(ex.id, v),
                              activeColor: block.color,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.name,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      decoration: isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: isDone
                                          ? Colors.grey[500]
                                          : Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    ex.duration,
                                    style: TextStyle(color: Colors.grey[400]),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.play_circle_fill,
                                color: block.color,
                                size: 34,
                              ),
                              onPressed: () => _openVideo(ex.videoUrl),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
