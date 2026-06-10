import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class CloudData {
  CloudData({
    required this.position,
    required this.scale,
    required this.speed,
  });
  Vector2 position;
  double scale;
  double speed;
}

class ParallaxBackground extends Component with HasGameRef {
  ParallaxBackground({required this.getDifficulty, required this.getScore});

  final String Function() getDifficulty;
  final int Function() getScore;

  final List<CloudData> _clouds = [];
  double _time = 0;
  final Random _rng = Random();

  @override
  void onMount() {
    super.onMount();
    final size = gameRef.size;
    for (int i = 0; i < 5; i++) {
      _clouds.add(
        CloudData(
          position: Vector2(_rng.nextDouble() * size.x, 30 + _rng.nextDouble() * 120),
          scale: 0.6 + _rng.nextDouble() * 0.8,
          speed: 10 + _rng.nextDouble() * 15,
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    final size = gameRef.size;

    for (final cloud in _clouds) {
      cloud.position.x -= cloud.speed * dt;
      if (cloud.position.x < -100 * cloud.scale) {
        cloud.position.x = size.x + 50;
        cloud.position.y = 30 + _rng.nextDouble() * 120;
        cloud.scale = 0.6 + _rng.nextDouble() * 0.8;
        cloud.speed = 10 + _rng.nextDouble() * 15;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final size = gameRef.size;
    final score = getScore();
    
    final themeScore = score % 40;
    Color skyTop;
    Color skyBottom;
    bool isNight = false;

    if (themeScore < 12) {
      skyTop = const Color(0xFF0EA5E9);
      skyBottom = const Color(0xFF38BDF8);
    } else if (themeScore < 22) {
      double ratio = (themeScore - 12) / 10.0;
      skyTop = Color.lerp(const Color(0xFF0EA5E9), const Color(0xFFEA580C), ratio)!;
      skyBottom = Color.lerp(const Color(0xFF38BDF8), const Color(0xFFF59E0B), ratio)!;
    } else if (themeScore < 34) {
      skyTop = const Color(0xFF030712);
      skyBottom = const Color(0xFF1F2937);
      isNight = true;
    } else {
      double ratio = (themeScore - 34) / 6.0;
      skyTop = Color.lerp(const Color(0xFF030712), const Color(0xFF0EA5E9), ratio)!;
      skyBottom = Color.lerp(const Color(0xFF1F2937), const Color(0xFF38BDF8), ratio)!;
    }

    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [skyTop, skyBottom],
      ).createShader(rect);
    canvas.drawRect(rect, paint);

    if (isNight) {
      final starPaint = Paint()..color = Colors.white;
      for (int i = 0; i < 20; i++) {
        final starX = (i * 73 + 41) % size.x;
        final starY = (i * 37 + 13) % (size.y * 0.4);
        final glow = 0.5 + 0.5 * sin(_time * 2 + i);
        starPaint.color = Colors.white.withOpacity(glow);
        canvas.drawCircle(Offset(starX, starY), 1 + (i % 2), starPaint);
      }
    }

    final hillPaint = Paint()..style = PaintingStyle.fill;
    
    hillPaint.color = isNight ? const Color(0xFF111827) : const Color(0xFF0284C7).withOpacity(0.5);
    final hillPath = Path();
    hillPath.moveTo(0, size.y);
    for (double x = 0; x <= size.x; x += 10) {
      final y = size.y * 0.65 + sin(x * 0.005 + _time * 0.05) * 20;
      hillPath.lineTo(x, y);
    }
    hillPath.lineTo(size.x, size.y);
    hillPath.close();
    canvas.drawPath(hillPath, hillPaint);

    hillPaint.color = isNight ? const Color(0xFF1F2937) : const Color(0xFF0369A1).withOpacity(0.7);
    final cityPath = Path();
    cityPath.moveTo(0, size.y);
    for (double x = 0; x <= size.x + 20; x += 40) {
      final hIndex = (x / 40).round();
      final height = 40 + (sin(hIndex * 1.7) * 20).abs();
      cityPath.lineTo(x, size.y * 0.72 - height);
      cityPath.lineTo(x + 30, size.y * 0.72 - height);
    }
    cityPath.lineTo(size.x, size.y);
    cityPath.close();
    canvas.drawPath(cityPath, hillPaint);

    if (isNight) {
      final windowPaint = Paint()..color = const Color(0xFFFEF08A);
      for (double x = 10; x < size.x; x += 40) {
        final hIndex = (x / 40).round();
        final height = 40 + (sin(hIndex * 1.7) * 20).abs();
        final top = size.y * 0.72 - height;
        if (height > 30) {
          canvas.drawRect(Rect.fromLTWH(x + 5, top + 10, 6, 6), windowPaint);
          canvas.drawRect(Rect.fromLTWH(x + 15, top + 20, 6, 6), windowPaint);
        }
      }
    }

    final cloudPaint = Paint()..color = Colors.white.withOpacity(isNight ? 0.15 : 0.6);
    for (final cloud in _clouds) {
      final cx = cloud.position.x;
      final cy = cloud.position.y;
      final cs = cloud.scale;
      
      canvas.drawCircle(Offset(cx, cy), 15 * cs, cloudPaint);
      canvas.drawCircle(Offset(cx - 10 * cs, cy + 5 * cs), 10 * cs, cloudPaint);
      canvas.drawCircle(Offset(cx + 10 * cs, cy + 5 * cs), 12 * cs, cloudPaint);
      canvas.drawCircle(Offset(cx + 20 * cs, cy + 8 * cs), 8 * cs, cloudPaint);
    }
  }
}
