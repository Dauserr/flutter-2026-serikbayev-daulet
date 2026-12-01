import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../insights_screen.dart';

class InsightsButton extends StatelessWidget {
  const InsightsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Reading insights',
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: Routes.insights),
            builder: (_) => const InsightsScreen(),
          ),
        );
      },
      icon: const Icon(Icons.insights_outlined),
    );
  }
}
