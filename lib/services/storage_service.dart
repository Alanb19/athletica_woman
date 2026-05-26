import 'package:shared_preferences/shared_preferences.dart';

import '../data/training_data.dart';
import '../models/exercise.dart';

class StorageService {
  static const String _kDonePrefix = 'done_v1:'; // done_v1:blockId:YYYY-MM-DD
  static const String _kReadinessPrefix = 'ready_v1:';
  static const String _kSleepPrefix = 'sleep_v1:'; // hours, double
  static const String _kEnergyPrefix = 'energy_v1:'; // 1-10
  static const String _kStressPrefix = 'stress_v1:'; // 1-10
  static const String _kStepsPrefix = 'steps_v1:'; // int

  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  static String dateKey(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  String _key(String blockId, DateTime d) =>
      '$_kDonePrefix$blockId:${dateKey(d)}';

  // ─── Done exercises per (block, date) ───
  Set<String> getDone(String blockId, DateTime d) {
    return (_prefs.getStringList(_key(blockId, d)) ?? const []).toSet();
  }

  Future<void> setDone(String blockId, DateTime d, Set<String> ids) async {
    await _prefs.setStringList(_key(blockId, d), ids.toList());
  }

  Future<void> toggleDone(
    String blockId,
    DateTime d,
    String id,
    bool value,
  ) async {
    final s = getDone(blockId, d);
    if (value) {
      s.add(id);
    } else {
      s.remove(id);
    }
    await setDone(blockId, d, s);
  }

  // ─── Readiness 1-10 ───
  int? getReadiness(DateTime d) =>
      _prefs.getInt(_kReadinessPrefix + dateKey(d));

  Future<void> setReadiness(DateTime d, int value) async {
    await _prefs.setInt(_kReadinessPrefix + dateKey(d), value);
  }

  // ─── Wellness inputs ───
  double? getSleep(DateTime d) => _prefs.getDouble(_kSleepPrefix + dateKey(d));
  Future<void> setSleep(DateTime d, double hours) async {
    await _prefs.setDouble(_kSleepPrefix + dateKey(d), hours);
  }

  int? getEnergy(DateTime d) => _prefs.getInt(_kEnergyPrefix + dateKey(d));
  Future<void> setEnergy(DateTime d, int v) async {
    await _prefs.setInt(_kEnergyPrefix + dateKey(d), v);
  }

  int? getStress(DateTime d) => _prefs.getInt(_kStressPrefix + dateKey(d));
  Future<void> setStress(DateTime d, int v) async {
    await _prefs.setInt(_kStressPrefix + dateKey(d), v);
  }

  int? getSteps(DateTime d) => _prefs.getInt(_kStepsPrefix + dateKey(d));
  Future<void> setSteps(DateTime d, int v) async {
    await _prefs.setInt(_kStepsPrefix + dateKey(d), v);
  }

  /// Averages for the week containing [anchor]. Returns null if no data.
  ({double? sleep, double? energy, double? stress, double? steps})
      weekWellnessAverages(DateTime anchor) {
    final monday = anchor.subtract(Duration(days: anchor.weekday - 1));
    final sleeps = <double>[];
    final energies = <int>[];
    final stresses = <int>[];
    final stepsList = <int>[];
    for (int i = 0; i < 7; i++) {
      final d = DateTime(monday.year, monday.month, monday.day + i);
      final s = getSleep(d);
      if (s != null) sleeps.add(s);
      final e = getEnergy(d);
      if (e != null) energies.add(e);
      final st = getStress(d);
      if (st != null) stresses.add(st);
      final p = getSteps(d);
      if (p != null) stepsList.add(p);
    }
    double? avgD(List<double> xs) =>
        xs.isEmpty ? null : xs.reduce((a, b) => a + b) / xs.length;
    double? avgI(List<int> xs) => xs.isEmpty
        ? null
        : xs.reduce((a, b) => a + b) / xs.length.toDouble();
    return (
      sleep: avgD(sleeps),
      energy: avgI(energies),
      stress: avgI(stresses),
      steps: avgI(stepsList),
    );
  }

  // ─── Weekly stats ───
  /// Counts (totalExercises, doneExercises, daysWithActivity) across the
  /// week containing [anchor], summing all blocks.
  ({int total, int done, int activeDays}) weekStats(DateTime anchor) {
    final monday = anchor.subtract(Duration(days: anchor.weekday - 1));
    int total = 0;
    int done = 0;
    int activeDays = 0;
    for (int i = 0; i < 7; i++) {
      final d = DateTime(monday.year, monday.month, monday.day + i);
      bool dayActive = false;
      for (final WorkoutBlock b in allBlocks) {
        total += b.exercises.length;
        final s = getDone(b.id, d);
        final inBlock =
            s.where((id) => b.exercises.any((e) => e.id == id)).length;
        done += inBlock;
        if (inBlock > 0) dayActive = true;
      }
      if (dayActive) activeDays++;
    }
    return (total: total, done: done, activeDays: activeDays);
  }

  /// Today's progress for the suggested block.
  ({int total, int done}) todayBlockProgress(WorkoutBlock b, DateTime d) {
    final s = getDone(b.id, d);
    final n =
        s.where((id) => b.exercises.any((e) => e.id == id)).length;
    return (total: b.exercises.length, done: n);
  }
}
