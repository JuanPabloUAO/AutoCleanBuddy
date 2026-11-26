import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'buddy_state.dart';

class BuddyCanvasPainter extends CustomPainter {
  final BuddyEmotion emotion;
  final double animationProgress; // 0.0 to 1.0 (from AnimationController)

  BuddyCanvasPainter({
    required this.emotion,
    required this.animationProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.42;

    // Breathing / bouncing offset
    final bobbing = math.sin(animationProgress * 2 * math.pi) * 3.5;
    final animatedCenter = Offset(center.dx, center.dy + bobbing);

    _drawAntenna(canvas, animatedCenter, radius);
    _drawHeadAndGlow(canvas, animatedCenter, radius);
    _drawFaceScreen(canvas, animatedCenter, radius);
    _drawEyesAndMouth(canvas, animatedCenter, radius);
    _drawSpecialEffects(canvas, animatedCenter, radius);
  }

  void _drawAntenna(Canvas canvas, Offset center, double radius) {
    final antennaPaint = Paint()
      ..color = const Color(0xFF00796B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final tipPaint = Paint()
      ..color = emotion == BuddyEmotion.alertReview
          ? Colors.deepOrangeAccent
          : const Color(0xFF26A69A)
      ..style = PaintingStyle.fill;

    // Draw little antenna stem
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy - radius - 14),
      antennaPaint,
    );

    // Tip orb with pulse
    final tipRadius = 5.0 + math.sin(animationProgress * 2 * math.pi) * 1.5;
    canvas.drawCircle(Offset(center.dx, center.dy - radius - 14), tipRadius, tipPaint);
  }

  void _drawHeadAndGlow(Canvas canvas, Offset center, double radius) {
    // Outer shadow / glow
    final glowPaint = Paint()
      ..color = const Color(0xFF80CBC4).withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, radius + 2, glowPaint);

    // Outer head shell (Teal metallic finish)
    final headGradient = RadialGradient(
      center: const Alignment(-0.25, -0.25),
      radius: 0.85,
      colors: const [
        Color(0xFFE0F2F1),
        Color(0xFF80CBC4),
        Color(0xFF00897B),
      ],
      stops: const [0.0, 0.6, 1.0],
    );

    final headPaint = Paint()
      ..shader = headGradient.createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, headPaint);

    // Head border highlight
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius - 1, borderPaint);
  }

  void _drawFaceScreen(Canvas canvas, Offset center, double radius) {
    // Dark glass LED visor/face screen
    final visorRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + 2),
        width: radius * 1.45,
        height: radius * 1.15,
      ),
      Radius.circular(radius * 0.45),
    );

    final visorPaint = Paint()
      ..color = const Color(0xFF1E272C)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(visorRect, visorPaint);

    final visorBorder = Paint()
      ..color = const Color(0xFF37474F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(visorRect, visorBorder);
  }

  void _drawEyesAndMouth(Canvas canvas, Offset center, double radius) {
    final eyePaint = Paint()
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final mouthPaint = Paint()
      ..color = Colors.cyanAccent.shade100
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final leftEyePos = Offset(center.dx - radius * 0.35, center.dy - 3);
    final rightEyePos = Offset(center.dx + radius * 0.35, center.dy - 3);

    switch (emotion) {
      case BuddyEmotion.happyIdle:
      case BuddyEmotion.celebratingDone:
        eyePaint.color = Colors.cyanAccent;
        // Cute smiling arched eyes ^ ^
        final leftPath = Path()
          ..moveTo(leftEyePos.dx - 9, leftEyePos.dy + 4)
          ..quadraticBezierTo(leftEyePos.dx, leftEyePos.dy - 7, leftEyePos.dx + 9, leftEyePos.dy + 4);
        final rightPath = Path()
          ..moveTo(rightEyePos.dx - 9, rightEyePos.dy + 4)
          ..quadraticBezierTo(rightEyePos.dx, rightEyePos.dy - 7, rightEyePos.dx + 9, rightEyePos.dy + 4);

        final archPaint = Paint()
          ..color = Colors.cyanAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round;

        canvas.drawPath(leftPath, archPaint);
        canvas.drawPath(rightPath, archPaint);

        // Gentle smiling mouth
        final mouthPath = Path()
          ..moveTo(center.dx - 8, center.dy + 14)
          ..quadraticBezierTo(center.dx, center.dy + 20, center.dx + 8, center.dy + 14);
        canvas.drawPath(mouthPath, mouthPaint);

        // Cute pink blush cheeks
        final blushPaint = Paint()..color = Colors.pinkAccent.withOpacity(0.4);
        canvas.drawCircle(Offset(leftEyePos.dx - 2, leftEyePos.dy + 11), 4.5, blushPaint);
        canvas.drawCircle(Offset(rightEyePos.dx + 2, rightEyePos.dy + 11), 4.5, blushPaint);
        break;

      case BuddyEmotion.sniffingSearching:
        eyePaint.color = Colors.amberAccent;
        // Wide curious scanning eyes
        canvas.drawCircle(leftEyePos, 7.5, eyePaint);
        canvas.drawCircle(rightEyePos, 7.5, eyePaint);
        // Small pupils
        canvas.drawCircle(Offset(leftEyePos.dx + 2, leftEyePos.dy), 3, Paint()..color = Colors.black);
        canvas.drawCircle(Offset(rightEyePos.dx + 2, rightEyePos.dy), 3, Paint()..color = Colors.black);
        // "O" shaped curious mouth
        canvas.drawCircle(Offset(center.dx, center.dy + 14), 4.0, mouthPaint);
        break;

      case BuddyEmotion.sweepingCleaning:
        eyePaint.color = Colors.lightBlueAccent;
        // Focused determined curved eyes
        final leftPath = Path()
          ..moveTo(leftEyePos.dx - 8, leftEyePos.dy + 2)
          ..lineTo(leftEyePos.dx + 8, leftEyePos.dy - 3);
        final rightPath = Path()
          ..moveTo(rightEyePos.dx - 8, rightEyePos.dy - 3)
          ..lineTo(rightEyePos.dx + 8, rightEyePos.dy + 2);

        final focusPaint = Paint()
          ..color = Colors.lightBlueAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round;

        canvas.drawPath(leftPath, focusPaint);
        canvas.drawPath(rightPath, focusPaint);

        // Determined straight grin
        canvas.drawLine(
          Offset(center.dx - 7, center.dy + 15),
          Offset(center.dx + 7, center.dy + 15),
          mouthPaint,
        );
        break;

      case BuddyEmotion.sleepingWaiting:
        final sleepPaint = Paint()
          ..color = Colors.indigo.shade200
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round;

        // Closed horizontal lines
        canvas.drawLine(Offset(leftEyePos.dx - 8, leftEyePos.dy), Offset(leftEyePos.dx + 8, leftEyePos.dy), sleepPaint);
        canvas.drawLine(Offset(rightEyePos.dx - 8, rightEyePos.dy), Offset(rightEyePos.dx + 8, rightEyePos.dy), sleepPaint);
        break;

      case BuddyEmotion.alertReview:
        eyePaint.color = Colors.deepOrangeAccent;
        // Wide alert round eyes
        canvas.drawCircle(leftEyePos, 8.5, eyePaint);
        canvas.drawCircle(rightEyePos, 8.5, eyePaint);
        // Little open alert mouth
        canvas.drawOval(
          Rect.fromCenter(center: Offset(center.dx, center.dy + 14), width: 8, height: 12),
          mouthPaint..color = Colors.deepOrangeAccent,
        );
        break;
    }
  }

  void _drawSpecialEffects(Canvas canvas, Offset center, double radius) {
    if (emotion == BuddyEmotion.celebratingDone) {
      // Star sparkles
      final starPaint = Paint()..color = Colors.amberAccent;
      final angle = animationProgress * 2 * math.pi;
      final starPos1 = Offset(center.dx + radius * 1.1 * math.cos(angle), center.dy + radius * 0.9 * math.sin(angle));
      canvas.drawCircle(starPos1, 3.5, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant BuddyCanvasPainter oldDelegate) {
    return oldDelegate.emotion != emotion || oldDelegate.animationProgress != animationProgress;
  }
}
