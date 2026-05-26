import 'package:flutter/material.dart';

import '../data/training_data.dart';
import 'block_screen.dart';

class SwimmingScreen extends StatelessWidget {
  const SwimmingScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const BlockScreen(block: swimmingBlock);
}
