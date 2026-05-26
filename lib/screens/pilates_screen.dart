import 'package:flutter/material.dart';

import '../data/training_data.dart';
import 'block_screen.dart';

class PilatesScreen extends StatelessWidget {
  const PilatesScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const BlockScreen(block: pilatesBlock);
}
