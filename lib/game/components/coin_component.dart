import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Coin {
  Coin({
    required this.position,
    this.radius = 12.0,
  });

  Vector2 position;
  double radius;
  double angle = 0;
  bool collected = false;
  double spinTime = Random().nextDouble() * 2 * pi;

  void update(double dt, double speed) {
    position.x -= speed * dt;
    spinTime += dt * 4;
  }

  Rect hitbox() {
    return Rect.fromCircle(center: Offset(position.x, position.y), radius: radius);
  }

  void render(Canvas canvas) {
    final scaleX = sin(spinTime);
    
    canvas.save();
    canvas.translate(position.x, position.y);
    canvas.scale(scaleX.abs(), 1.0);

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius));
      
    canvas.drawCircle(Offset.zero, radius, paint);

    final innerPaint = Paint()
      ..color = const Color(0xFFFEF08A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(Offset.zero, radius * 0.7, innerPaint);

    final centerPaint = Paint()..color = const Color(0xFFD97706);
    canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: radius * 0.3, height: radius * 0.3), centerPaint);

    canvas.restore();
  }
}
