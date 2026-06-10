import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class GameParticle {
  GameParticle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.maxLife,
    this.isFeather = false,
  }) : life = maxLife;

  Vector2 position;
  Vector2 velocity;
  Color color;
  double size;
  double life;
  double maxLife;
  bool isFeather;
  double angle = 0;
  double spin = Random().nextDouble() * 4 - 2;

  void update(double dt) {
    life -= dt;
    position += velocity * dt;
    velocity.y += 200 * dt;
    angle += spin * dt;
  }
}

class ParticleManager extends Component {
  final List<GameParticle> particles = [];

  void spawnFeather(Vector2 pos, Color color) {
    final rng = Random();
    particles.add(
      GameParticle(
        position: pos.clone(),
        velocity: Vector2(-50 - rng.nextDouble() * 50, rng.nextDouble() * 60 - 30),
        color: color.withOpacity(0.8),
        size: 6 + rng.nextDouble() * 8,
        maxLife: 0.6 + rng.nextDouble() * 0.4,
        isFeather: true,
      ),
    );
  }

  void spawnExplosion(Vector2 pos, Color color) {
    final rng = Random();
    for (int i = 0; i < 20; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 80 + rng.nextDouble() * 120;
      particles.add(
        GameParticle(
          position: pos.clone(),
          velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
          color: color,
          size: 4 + rng.nextDouble() * 6,
          maxLife: 0.5 + rng.nextDouble() * 0.5,
        ),
      );
    }
  }

  void spawnCoinSparkles(Vector2 pos) {
    final rng = Random();
    for (int i = 0; i < 8; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 40 + rng.nextDouble() * 60;
      particles.add(
        GameParticle(
          position: pos.clone(),
          velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
          color: const Color(0xFFFBBF24),
          size: 3 + rng.nextDouble() * 3,
          maxLife: 0.3 + rng.nextDouble() * 0.3,
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    for (final p in particles) {
      p.update(dt);
    }
    particles.removeWhere((p) => p.life <= 0);
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      paint.color = p.color.withOpacity(alpha);

      canvas.save();
      canvas.translate(p.position.x, p.position.y);
      canvas.rotate(p.angle);

      if (p.isFeather) {
        final path = Path();
        path.moveTo(0, -p.size / 2);
        path.quadraticBezierTo(p.size * 0.4, -p.size * 0.2, p.size * 0.2, p.size / 2);
        path.quadraticBezierTo(-p.size * 0.4, p.size * 0.2, 0, -p.size / 2);
        canvas.drawPath(path, paint);
      } else {
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size), paint);
      }
      canvas.restore();
    }
  }
}
