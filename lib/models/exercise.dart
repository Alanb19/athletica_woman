import 'package:flutter/material.dart';

class Exercise {
  final String id;
  final String name;
  final String duration;
  final String videoUrl;

  const Exercise({
    required this.id,
    required this.name,
    required this.duration,
    required this.videoUrl,
  });
}

class WorkoutBlock {
  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<Exercise> exercises;

  const WorkoutBlock({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.exercises,
  });
}
