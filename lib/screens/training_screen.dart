import 'package:flutter/material.dart';

import '../data/training_data.dart';
import 'block_screen.dart';

class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const BlockScreen(block: upperBlock);
}
