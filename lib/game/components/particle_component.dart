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
