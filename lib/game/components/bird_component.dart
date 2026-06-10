import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game_state.dart';

class BirdComponent extends PositionComponent {
  BirdComponent({required this.sprite}) {
    size = Vector2(44, 32);
    anchor = Anchor.center;
  }

  final Sprite sprite;
  double velocity = 0;
  double _time = 0;
  
  BirdSkin skin = BirdSkin.classic;
  String activePowerUp = 'none';

  Rect get hitbox {
    final shrinkFactor = activePowerUp == 'shrink' ? 0.6 : 1.0;
    final hitWidth = size.x * 0.72 * shrinkFactor;
    final hitHeight = size.y * 0.72 * shrinkFactor;
    return Rect.fromCenter(
      center: Offset(position.x, position.y),
      width: hitWidth,
      height: hitHeight,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    canvas.save();

    final shrinkFactor = activePowerUp == 'shrink' ? 0.6 : 1.0;
    canvas.scale(shrinkFactor, shrinkFactor);

    final diameter = size.x < size.y ? size.x : size.y;
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: diameter,
      height: diameter,
    );

    if (skin == BirdSkin.classic) {
      final clip = Path()..addOval(rect);
      canvas.save();
      canvas.clipPath(clip);
      sprite.renderRect(canvas, rect);
      canvas.restore();
      
      final borderPaint = Paint()
        ..color = const Color(0xFFFACC15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawOval(rect, borderPaint);
    } else {
      Color primaryColor;
      Color secondaryColor;
      Color eyeColor = Colors.white;

      switch (skin) {
        case BirdSkin.red:
          primaryColor = const Color(0xFFEF4444);
          secondaryColor = const Color(0xFFB91C1C);
          break;
        case BirdSkin.blue:
          primaryColor = const Color(0xFF3B82F6);
          secondaryColor = const Color(0xFF1D4ED8);
          break;
        case BirdSkin.golden:
          primaryColor = const Color(0xFFFBBF24);
          secondaryColor = const Color(0xFFB45309);
          eyeColor = const Color(0xFFFEF08A);
          break;
        case BirdSkin.cyber:
          primaryColor = const Color(0xFFA855F7);
          secondaryColor = const Color(0xFF6B21A8);
          eyeColor = const Color(0xFF22D3EE);
          break;
        default:
          primaryColor = Colors.grey;
          secondaryColor = Colors.black;
      }

      final bodyPaint = Paint()
        ..shader = LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect);
      
      canvas.drawCircle(Offset.zero, diameter / 2, bodyPaint);
      
      final borderPaint = Paint()
        ..color = eyeColor.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(Offset.zero, diameter / 2, borderPaint);

      canvas.drawCircle(Offset(diameter * 0.2, -diameter * 0.15), diameter * 0.15, Paint()..color = eyeColor);
      canvas.drawCircle(Offset(diameter * 0.22, -diameter * 0.15), diameter * 0.06, Paint()..color = Colors.black);

      final beakPath = Path()
        ..moveTo(diameter * 0.4, -diameter * 0.05)
        ..lineTo(diameter * 0.7, 0)
        ..lineTo(diameter * 0.4, diameter * 0.15)
        ..close();
      canvas.drawPath(beakPath, Paint()..color = const Color(0xFFF97316));

      final flap = sin(_time * 15) * (diameter * 0.1);
      final wingPath = Path()
        ..moveTo(-diameter * 0.3, 0)
        ..quadraticBezierTo(-diameter * 0.1, -diameter * 0.25 + flap, 0, flap)
        ..quadraticBezierTo(-diameter * 0.15, diameter * 0.2, -diameter * 0.3, 0)
        ..close();
      canvas.drawPath(wingPath, Paint()..color = secondaryColor);
    }

    if (activePowerUp == 'shield') {
      final shieldPaint = Paint()
        ..color = const Color(0xFF60A5FA).withOpacity(0.5 + 0.2 * sin(_time * 8))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;
      canvas.drawCircle(Offset.zero, diameter / 2 + 6, shieldPaint);
    }

    if (activePowerUp == 'magnet') {
      final magnetPaint = Paint()
        ..color = const Color(0xFFC084FC).withOpacity(0.3 + 0.1 * sin(_time * 6))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(Offset.zero, diameter / 2 + 12 + 4 * sin(_time * 4), magnetPaint);
    }

    canvas.restore();
  }
}
