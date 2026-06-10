import 'dart:math';
import 'package:flutter/material.dart';

class PipePair {
  PipePair({
    required this.x,
    required this.gapCenter,
    required this.width,
    required this.gapHeight,
    this.moveSpeed = 0,
  });

  double x;
  double gapCenter;
  double width;
  double gapHeight;
  double moveSpeed;
  bool passed = false;
  double _time = Random().nextDouble() * 10;
  double _initialGapCenter = 0;

  void update(double dt, double speed, double groundHeight, double screenHeight) {
    if (_initialGapCenter == 0) {
      _initialGapCenter = gapCenter;
    }
    
    x -= speed * dt;
    _time += dt;
    
    if (moveSpeed != 0) {
      final range = 50.0;
      gapCenter = _initialGapCenter + sin(_time * moveSpeed) * range;
      
      final minCenter = gapHeight * 0.8;
      final maxCenter = screenHeight - groundHeight - gapHeight * 0.8;
      gapCenter = gapCenter.clamp(minCenter, maxCenter);
    }
  }

  Rect topRect(double groundHeight, double screenHeight) {
    final topHeight = max<double>(0.0, gapCenter - gapHeight / 2);
    return Rect.fromLTWH(x, 0, width, topHeight);
  }

  Rect bottomRect(double groundHeight, double screenHeight) {
    final bottomTop = gapCenter + gapHeight / 2;
    final bottomHeight = max<double>(
      0.0,
      screenHeight - groundHeight - bottomTop,
    );
    return Rect.fromLTWH(x, bottomTop, width, bottomHeight);
  }

  bool collidesWith(Rect birdRect, double groundHeight, double screenHeight) {
    return topRect(groundHeight, screenHeight).overlaps(birdRect) ||
        bottomRect(groundHeight, screenHeight).overlaps(birdRect);
  }

  void render(Canvas canvas, double groundHeight, double screenHeight) {
    final top = topRect(groundHeight, screenHeight);
    final bottom = bottomRect(groundHeight, screenHeight);

    _drawSinglePipe(canvas, top, isTop: true);
    _drawSinglePipe(canvas, bottom, isTop: false);
  }

  void _drawSinglePipe(Canvas canvas, Rect rect, {required bool isTop}) {
    if (rect.height <= 0) return;

    final pipeGradient = const LinearGradient(
      colors: [Color(0xFF15803D), Color(0xFF22C55E), Color(0xFF16A34A)],
      stops: [0.0, 0.3, 1.0],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ).createShader(rect);

    final pipePaint = Paint()..shader = pipeGradient;
    
    final bodyRRect = RRect.fromRectAndCorners(
      rect,
      topLeft: isTop ? Radius.zero : const Radius.circular(4),
      topRight: isTop ? Radius.zero : const Radius.circular(4),
      bottomLeft: isTop ? const Radius.circular(4) : Radius.zero,
      bottomRight: isTop ? const Radius.circular(4) : Radius.zero,
    );
    canvas.drawRRect(bodyRRect, pipePaint);

    final capHeight = 22.0;
    final capWidth = width + 8.0;
    final capX = rect.left - 4.0;
    final capY = isTop ? rect.bottom - capHeight : rect.top;
    final capRect = Rect.fromLTWH(capX, capY, capWidth, capHeight);

    final capGradient = const LinearGradient(
      colors: [Color(0xFF166534), Color(0xFF4ADE80), Color(0xFF15803D)],
      stops: [0.0, 0.3, 1.0],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ).createShader(capRect);

    final capPaint = Paint()..shader = capGradient;
    final capRRect = RRect.fromRectAndRadius(capRect, const Radius.circular(4));
    
    canvas.drawRRect(capRRect, capPaint);

    final outlinePaint = Paint()
      ..color = const Color(0xFF064E3B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRRect(bodyRRect, outlinePaint);
    canvas.drawRRect(capRRect, outlinePaint);
  }
}
