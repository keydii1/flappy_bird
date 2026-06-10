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
}
