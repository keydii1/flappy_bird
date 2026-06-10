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
}
