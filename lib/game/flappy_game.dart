import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'components/bird_component.dart';
import 'components/pipe_pair_component.dart';
import 'components/parallax_background.dart';
import 'components/particle_component.dart';
import 'components/floating_text.dart';
import 'components/coin_component.dart';
import 'components/powerup_component.dart';
import 'game_controller.dart';
import 'game_state.dart';

class FlappyGame extends FlameGame with TapCallbacks {
  FlappyGame({required this.controller});

  final GameController controller;

  BirdComponent? _bird;
  bool _birdReady = false;
  final List<PipePair> _pipes = [];
  final List<Coin> _coins = [];
  final List<PowerUp> _powerups = [];

  late ParallaxBackground _background;
  late ParticleManager _particles;
  late FloatingTextManager _floatingTexts;

  Vector2 _screenSize = Vector2.zero();
  double _groundHeight = 90;
  double _spawnTimer = 0;
  double _bobTime = 0;
  double _shakeTimer = 0;
  double _shakeIntensity = 0;
  double _groundScroll = 0;

  double get _gravity => 920;
  double get _flapVelocity => -310;
  
  double get _pipeSpeed {
    final diff = controller.snapshot.difficulty;
    double base = 160;
    if (diff == Difficulty.easy) base = 130;
    if (diff == Difficulty.hard) base = 190;
    return base + min(controller.snapshot.score * 1.5, 60.0);
  }

  double get _spawnInterval {
    final speed = _pipeSpeed;
    return 300.0 / speed;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    _background = ParallaxBackground(
      getDifficulty: () => controller.snapshot.difficulty.name,
      getScore: () => controller.snapshot.score,
    );
    add(_background);

    final image = await images.load('image.png');
    _bird = BirdComponent(sprite: Sprite(image));
    _birdReady = true;
    add(_bird!);

    _particles = ParticleManager();
    _floatingTexts = FloatingTextManager();
    add(_particles);
    add(_floatingTexts);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _screenSize = size;
    _groundHeight = max<double>(75.0, size.y * 0.13);
    final phase = controller.snapshot.phase;
    if (phase == GamePhase.menu || phase == GamePhase.ready || phase == GamePhase.countdown) {
      resetForMenu();
    }
  }

  void triggerScreenShake({double duration = 0.4, double intensity = 8.0}) {
    if (controller.snapshot.screenShakeEnabled) {
      _shakeTimer = duration;
      _shakeIntensity = intensity;
    }
  }

  void resetForMenu() {
    if (_screenSize.x == 0 || _screenSize.y == 0) return;
    if (!_birdReady || _bird == null) return;
    
    _pipes.clear();
    _coins.clear();
    _powerups.clear();
    _spawnTimer = 0;
    _bobTime = 0;
    _groundScroll = 0;
    _shakeTimer = 0;
    _shakeIntensity = 0;
    
    _bird!.velocity = 0;
    _bird!.angle = 0;
    _bird!.position = _birdStart;
    _bird!.skin = controller.snapshot.selectedSkin;
    _bird!.activePowerUp = 'none';
  }

  void resetForNewRound() {
    resetForMenu();
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    final phase = controller.snapshot.phase;
    if (!_birdReady || _bird == null) return;

    if (phase == GamePhase.menu) {
      controller.startGame();
      return;
    }

    if (phase == GamePhase.ready) {
      controller.startPlaying();
      _flap();
      return;
    }

    if (phase == GamePhase.playing) {
      _flap();
    }
  }

  void _flap() {
    if (_bird == null) return;
    final flapVol = controller.snapshot.activePowerUp == 'shrink' ? _flapVelocity * 0.9 : _flapVelocity;
    _bird!.velocity = flapVol;
    controller.playFlapSound();
    controller.incrementFlaps();

    Color primaryColor = const Color(0xFFFBBF24);
    switch (_bird!.skin) {
      case BirdSkin.red:
        primaryColor = const Color(0xFFEF4444);
        break;
      case BirdSkin.blue:
        primaryColor = const Color(0xFF3B82F6);
        break;
      case BirdSkin.golden:
        primaryColor = const Color(0xFFF59E0B);
        break;
      case BirdSkin.cyber:
        primaryColor = const Color(0xFFA855F7);
        break;
      default:
        primaryColor = const Color(0xFFFBBF24);
    }
    _particles.spawnFeather(_bird!.position - Vector2(16, 0), primaryColor);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_screenSize.x == 0 || _screenSize.y == 0) return;
    if (!_birdReady || _bird == null) return;

    final phase = controller.snapshot.phase;
    
    _bird!.skin = controller.snapshot.selectedSkin;
    _bird!.activePowerUp = controller.snapshot.activePowerUp;

    if (phase == GamePhase.ready) {
      _bobTime += dt;
      _bird!.position = _birdStart + Vector2(0, sin(_bobTime * 3) * 6);
      return;
    }

    if (phase == GamePhase.countdown) {
      _bobTime += dt;
      _bird!.position = _birdStart + Vector2(0, sin(_bobTime * 3) * 6);
      return;
    }

    if (phase != GamePhase.playing) return;

    controller.updatePowerUpDuration(dt);

    _bird!.velocity += _gravity * dt;
    _bird!.position.y += _bird!.velocity * dt;
    _bird!.angle = (_bird!.velocity / 450).clamp(-0.6, 0.8);

    _groundScroll = (_groundScroll + _pipeSpeed * dt) % 24;

    _spawnTimer += dt;
    if (_spawnTimer >= _spawnInterval) {
      _spawnTimer = 0;
      _spawnPipeAndItems();
    }

    for (final pipe in _pipes) {
      pipe.update(dt, _pipeSpeed, _groundHeight, _screenSize.y);
      
      if (!pipe.passed && pipe.x + pipe.width < _bird!.position.x) {
        pipe.passed = true;
        controller.addScore();
        _floatingTexts.spawnText("+1", _bird!.position - Vector2(0, 30), Colors.greenAccent, fontSize: 22);
      }
    }

    for (final coin in _coins) {
      coin.update(dt, _pipeSpeed);
      
      if (controller.snapshot.activePowerUp == 'magnet' && !coin.collected) {
        final dist = _bird!.position.distanceTo(coin.position);
        if (dist < 150) {
          final dir = (_bird!.position - coin.position).normalized();
          coin.position += dir * 280 * dt;
        }
      }

      if (!coin.collected && coin.hitbox().overlaps(_bird!.hitbox)) {
        coin.collected = true;
        controller.addCoin();
        _particles.spawnCoinSparkles(coin.position);
        _floatingTexts.spawnText("+1 Coin", coin.position, const Color(0xFFFBBF24), fontSize: 18);
      }
    }

    for (final powerup in _powerups) {
      powerup.update(dt, _pipeSpeed);
      if (powerup.hitbox().overlaps(_bird!.hitbox)) {
        controller.collectPowerUp(powerup.type);
        powerup.position.x = -100;
        _floatingTexts.spawnText(
          powerup.type.toUpperCase(),
          _bird!.position - Vector2(0, 40),
          powerup.type == 'shield' ? Colors.blue : (powerup.type == 'shrink' ? Colors.green : Colors.purple),
          fontSize: 20,
        );
      }
    }

    _pipes.removeWhere((pipe) => pipe.x + pipe.width < -40);
    _coins.removeWhere((coin) => coin.position.x + coin.radius < -20 || coin.collected);
    _powerups.removeWhere((powerup) => powerup.position.x + powerup.size < -20);

    if (_shakeTimer > 0) {
      _shakeTimer -= dt;
    }

    final birdRect = _bird!.hitbox;
    
    if (_hitCeiling(birdRect)) {
      _handleCrash();
      return;
    }

    if (_hitGround(birdRect)) {
      _handleCrash();
      return;
    }

    for (final pipe in _pipes) {
      if (pipe.collidesWith(birdRect, _groundHeight, _screenSize.y)) {
        if (controller.snapshot.activePowerUp == 'shield') {
          controller.collectPowerUp('none');
          pipe.x = -200;
          triggerScreenShake(duration: 0.2, intensity: 4);
          _particles.spawnExplosion(_bird!.position, const Color(0xFF60A5FA));
          _floatingTexts.spawnText("SHIELD BLOCKED!", _bird!.position, Colors.blue, fontSize: 18);
          continue;
        }
        
        _handleCrash();
        return;
      }
    }
  }

  void _handleCrash() {
    triggerScreenShake();
    _particles.spawnExplosion(_bird!.position, Colors.redAccent);
    controller.playHitSound();
    controller.gameOver();
  }

  bool _hitGround(Rect birdRect) {
    return birdRect.bottom >= _screenSize.y - _groundHeight;
  }

  bool _hitCeiling(Rect birdRect) {
    return birdRect.top <= 0;
  }

  void _spawnPipeAndItems() {
    final gapHeight = max<double>(120.0, _screenSize.y * (controller.snapshot.difficulty == Difficulty.easy ? 0.26 : (controller.snapshot.difficulty == Difficulty.hard ? 0.18 : 0.22)));
    final minCenter = gapHeight * 0.8;
    final maxCenter = _screenSize.y - _groundHeight - gapHeight * 0.8;
    final gapCenter = minCenter + Random().nextDouble() * (maxCenter - minCenter);

    double moveSpeed = 0;
    if (controller.snapshot.difficulty == Difficulty.hard) {
      if (Random().nextDouble() < 0.6) {
        moveSpeed = 0.8 + Random().nextDouble() * 0.8;
      }
    }

    final pipeX = _screenSize.x + 40;
    _pipes.add(
      PipePair(
        x: pipeX,
        gapCenter: gapCenter,
        width: 64,
        gapHeight: gapHeight,
        moveSpeed: moveSpeed,
      ),
    );

    final rng = Random();
    if (rng.nextDouble() < 0.7) {
      _coins.add(
        Coin(
          position: Vector2(pipeX + 32, gapCenter + (rng.nextDouble() * 40 - 20)),
        ),
      );
    }

    if (rng.nextDouble() < 0.12) {
      final types = ['shield', 'shrink', 'magnet'];
      final chosen = types[rng.nextInt(types.length)];
      _powerups.add(
        PowerUp(
          position: Vector2(pipeX + 90, gapCenter + (rng.nextDouble() * 60 - 30)),
          type: chosen,
        ),
      );
    }
  }

  Vector2 get _birdStart {
    return Vector2(_screenSize.x * 0.3, _screenSize.y * 0.42);
  }

  @override
  void render(Canvas canvas) {
    if (_shakeTimer > 0) {
      final shakeX = (Random().nextDouble() * 2 - 1) * _shakeIntensity;
      final shakeY = (Random().nextDouble() * 2 - 1) * _shakeIntensity;
      canvas.save();
      canvas.translate(shakeX, shakeY);
    }

    super.render(canvas);

    for (final pipe in _pipes) {
      pipe.render(canvas, _groundHeight, _screenSize.y);
    }

    for (final coin in _coins) {
      coin.render(canvas);
    }

    for (final powerup in _powerups) {
      powerup.render(canvas);
    }

    _drawGround(canvas);

    if (_shakeTimer > 0) {
      canvas.restore();
    }
  }

  void _drawGround(Canvas canvas) {
    final topY = _screenSize.y - _groundHeight;
    final groundRect = Rect.fromLTWH(0, topY, _screenSize.x, _groundHeight);
    
    final groundPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFF92400E), const Color(0xFF78350F)],
      ).createShader(groundRect);
    canvas.drawRect(groundRect, groundPaint);

    final grassHeight = 10.0;
    final grassPaint = Paint()..color = const Color(0xFF059669);
    final grassLightPaint = Paint()..color = const Color(0xFF10B981);

    final grassRect = Rect.fromLTWH(0, topY, _screenSize.x, grassHeight);
    canvas.drawRect(grassRect, grassPaint);

    final path = Path();
    double startX = -_groundScroll;
    while (startX < _screenSize.x + 24) {
      path.moveTo(startX, topY);
      path.lineTo(startX + 12, topY + grassHeight + 4);
      path.lineTo(startX + 24, topY);
      startX += 24;
    }
    canvas.drawPath(path, grassLightPaint);

    final linePaint = Paint()
      ..color = const Color(0xFF047857)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(Offset(0, topY), Offset(_screenSize.x, topY), linePaint);

    final pebblePaint = Paint()..color = const Color(0xFF451A03);
    double pebbleX = -_groundScroll;
    while (pebbleX < _screenSize.x + 40) {
      canvas.drawCircle(Offset(pebbleX + 8, topY + 28), 2.5, pebblePaint);
      canvas.drawCircle(Offset(pebbleX + 26, topY + 45), 1.8, pebblePaint);
      pebbleX += 40;
    }
  }
}
