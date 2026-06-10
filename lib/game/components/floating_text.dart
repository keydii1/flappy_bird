import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class FloatingText {
  FloatingText({
    required this.text,
    required this.position,
    required this.color,
    this.fontSize = 18.0,
  });

  String text;
  Vector2 position;
  Color color;
  double fontSize;
  double life = 0.8;
  double maxLife = 0.8;
}

class FloatingTextManager extends Component {
  final List<FloatingText> texts = [];

  void spawnText(String text, Vector2 pos, Color color, {double fontSize = 18.0}) {
    texts.add(FloatingText(text: text, position: pos.clone(), color: color, fontSize: fontSize));
  }

  @override
  void update(double dt) {
    super.update(dt);
    for (final t in texts) {
      t.life -= dt;
      t.position.y -= 40 * dt;
    }
    texts.removeWhere((t) => t.life <= 0);
  }

  @override
  void render(Canvas canvas) {
    for (final t in texts) {
      final alpha = (t.life / t.maxLife).clamp(0.0, 1.0);
      final textPainter = TextPainter(
        text: TextSpan(
          text: t.text,
          style: TextStyle(
            color: t.color.withOpacity(alpha),
            fontSize: t.fontSize,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(alpha * 0.8),
                offset: const Offset(1.5, 1.5),
                blurRadius: 2.0,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(t.position.x - textPainter.width / 2, t.position.y - textPainter.height / 2),
      );
    }
  }
}
