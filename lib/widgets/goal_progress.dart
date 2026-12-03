import 'package:flutter/material.dart';

import '../core/brand.dart';

class GoalProgress extends StatelessWidget {
  const GoalProgress({
    super.key,
    required this.collected,
    required this.target,
    required this.percent,
  });

  final num collected;
  final num target;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final progress =
        target > 0 ? (percent / 100).clamp(0.0, 1.0).toDouble() : 0.0;
    final remaining = target - collected;

    return Row(
      children: [
        SizedBox(
          width: 84,
          height: 84,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 9,
                color: Brand.sage,
                backgroundColor: Brand.eucalyptus,
              ),
              Text(
                target > 0 ? '$percent%' : 'No goal',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ugx(collected),
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              Text(target > 0 ? 'raised of ${ugx(target)} goal' : 'raised'),
              if (target > 0)
                Text(
                  remaining > 0
                      ? '${ugx(remaining)} to go'
                      : 'Fundraising goal reached',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                )
              else
                const Text('No fundraising goal set'),
            ],
          ),
        ),
      ],
    );
  }
}
