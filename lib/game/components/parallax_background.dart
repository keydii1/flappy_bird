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
}
