import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class BleRadarPainter extends CustomPainter {
  final double scanAngle;
  final double pulseValue;
  final int userCount;
  final bool isScanning;

  BleRadarPainter({
    required this.scanAngle,
    required this.pulseValue,
    required this.userCount,
    required this.isScanning,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Draw rings
    for (int i = 1; i <= 3; i++) {
      final radius = maxRadius * (i / 3);
      final paint = Paint()
        ..color = AppTheme.ink.withOpacity(0.06)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawCircle(center, radius, paint);
    }

    // Draw sweep if scanning
    if (isScanning) {
      final sweepPaint = Paint()
        ..shader = SweepGradient(
          colors: [
            AppTheme.pulse.withOpacity(0),
            AppTheme.pulse.withOpacity(0.15),
            AppTheme.pulse.withOpacity(0),
          ],
          stops: const [0.0, 0.85, 1.0],
          startAngle: scanAngle - 0.5,
          endAngle: scanAngle + 0.3,
        ).createShader(Rect.fromCircle(center: center, radius: maxRadius))
        ..style = PaintingStyle.fill;

      canvas.drawCircle(center, maxRadius, sweepPaint);

      // Sweep line
      final linePaint = Paint()
        ..color = AppTheme.pulse.withOpacity(0.6)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;

      canvas.drawLine(
        center,
        Offset(
          center.dx + maxRadius * math.cos(scanAngle),
          center.dy + maxRadius * math.sin(scanAngle),
        ),
        linePaint,
      );
    }

    // Draw pulse ring
    final pulsePaint = Paint()
      ..color = AppTheme.pulse.withOpacity(0.15 * (1 - pulseValue))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, maxRadius * 0.3 + (maxRadius * 0.2 * pulseValue), pulsePaint);

    // Draw detected user dots
    if (userCount > 0) {
      final dotPaint = Paint()
        ..color = AppTheme.pulse
        ..style = PaintingStyle.fill;

      for (int i = 0; i < math.min(userCount, 8); i++) {
        final angle = (i / userCount) * 2 * math.pi;
        final dist = maxRadius * (0.4 + (i % 3) * 0.15);
        final x = center.dx + dist * math.cos(angle);
        final y = center.dy + dist * math.sin(angle);

        // Glow
        canvas.drawCircle(
          Offset(x, y),
          8,
          Paint()..color = AppTheme.pulse.withOpacity(0.15),
        );
        canvas.drawCircle(Offset(x, y), 4, dotPaint);
      }
    }

    // Draw center dot (you)
    canvas.drawCircle(
      center,
      8,
      Paint()..color = AppTheme.ink,
    );
    canvas.drawCircle(
      center,
      5,
      Paint()..color = AppTheme.paper,
    );
  }

  @override
  bool shouldRepaint(BleRadarPainter old) =>
      old.scanAngle != scanAngle ||
      old.pulseValue != pulseValue ||
      old.userCount != userCount ||
      old.isScanning != isScanning;
}
