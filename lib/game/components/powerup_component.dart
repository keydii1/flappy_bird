import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class PowerUp {
  PowerUp({
    required this.position,
    required this.type,
    this.size = 28.0,
  });

  Vector2 position;
  String type;
  double size;
  double _time = 0;

  void update(double dt, double speed) {
    position.x -= speed * dt;
    _time += dt;
  }

  Rect hitbox() {
    return Rect.fromCenter(center: Offset(position.x, position.y), width: size, height: size);
  }

  void render(Canvas canvas) {
    final floatOffset = sin(_time * 4) * 4;
    canvas.save();
    canvas.translate(position.x, position.y + floatOffset);

    Color themeColor;
    String symbol;
    switch (type) {
      case 'shield':
        themeColor = const Color(0xFF3B82F6);
        symbol = 'S';
        break;
      case 'shrink':
        themeColor = const Color(0xFF10B981);
        symbol = 'V';
        break;
      case 'magnet':
        themeColor = const Color(0xFF8B5CF6);
        symbol = 'M';
        break;
      default:
        themeColor = Colors.grey;
        symbol = '?';
    }

    final bgPaint = Paint()
      ..shader = LinearGradient(
        colors: [themeColor.withOpacity(0.8), themeColor.withOpacity(0.4)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: size / 2))
      ..style = PaintingStyle.fill;
    
    final borderPaint = Paint()
      ..color = themeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(Offset.zero, size / 2, bgPaint);
    canvas.drawCircle(Offset.zero, size / 2, borderPaint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: symbol,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14.0,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));

    canvas.restore();
  }
}
