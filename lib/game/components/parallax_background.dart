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
