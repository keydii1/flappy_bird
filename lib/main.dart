import 'dart:async';
import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game/flappy_game.dart';
import 'game/game_audio.dart';
import 'game/game_controller.dart';
import 'game/game_state.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final audio = GameAudio();
  await audio.init();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        gameAudioProvider.overrideWithValue(audio),
      ],
      child: const FlappyApp(),
    ),
  );
}

class FlappyApp extends StatelessWidget {
  const FlappyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flappy Bird Ultra',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Courier',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.secondary,
          brightness: Brightness.dark,
        ),
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late final FlappyGame _game;

  @override
  void initState() {
    super.initState();
    final controller = ref.read(gameControllerProvider.notifier);
    _game = FlappyGame(controller: controller);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<GameState>(gameControllerProvider, (previous, next) {
      if (previous?.phase != next.phase) {
        if (next.phase == GamePhase.menu) {
          _game.resetForMenu();
        }
        if (next.phase == GamePhase.ready) {
          _game.resetForNewRound();
        }
      }
    });

    final state = ref.watch(gameControllerProvider);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: GameWidget(game: _game)),
          if (state.phase == GamePhase.menu) _MenuOverlay(state: state),
          if (state.phase == GamePhase.countdown) const _CountdownOverlay(),
          if (state.phase == GamePhase.ready && state.showTutorial)
            const _TutorialOverlay(),
          if (state.phase == GamePhase.gameOver) _GameOverOverlay(state: state),
          if (state.phase != GamePhase.menu && state.phase != GamePhase.countdown) _HudOverlay(state: state),
          const _AchievementToastListener(),
        ],
      ),
    );
  }
}

class GlassBox extends StatelessWidget {
  const GlassBox({
    super.key,
    required this.child,
    this.borderRadius = 16.0,
    this.padding = 16.0,
  });

  final Widget child;
  final double borderRadius;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
        child: Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: AppColors.glassBackground,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: AppColors.glassBorder, width: 1.5),
          ),
          child: child,
        ),
      ),
    );
  }
}

class RetroButton extends StatelessWidget {
  const RetroButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color = AppColors.secondary,
    this.height = 48.0,
  });

  final String text;
  final VoidCallback onPressed;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            border: const Border(
              bottom: BorderSide(color: Colors.black38, width: 4),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuOverlay extends ConsumerWidget {
  const _MenuOverlay({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: GlassBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'FLAPPY BIRD',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: AppColors.accent,
                        letterSpacing: 2,
                        shadows: [
                          Shadow(color: Colors.red, offset: Offset(-1.5, -1.5), blurRadius: 2),
                          Shadow(color: Colors.blue, offset: Offset(1.5, 1.5), blurRadius: 2),
                          Shadow(color: Colors.black, offset: Offset(3, 3), blurRadius: 4),
                        ],
                      ),
                    ),
                    const Text(
                      'ULTRA EDITION',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatInfo(title: 'High Score', value: '${state.bestScore}'),
                        Container(width: 1.5, height: 30, color: Colors.white24),
                        _StatInfo(title: 'Coins', value: '${state.coins}', icon: Icons.monetization_on),
                      ],
                    ),
                    const SizedBox(height: 24),
                    RetroButton(
                      text: 'PLAY',
                      color: AppColors.accent,
                      onPressed: () {
                        ref.read(gameControllerProvider.notifier).startGame();
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: RetroButton(
                            text: 'SHOP',
                            onPressed: () => _showShop(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: RetroButton(
                            text: 'STATS',
                            onPressed: () => _showStats(context, state),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    RetroButton(
                      text: 'SETTINGS',
                      color: Colors.blueGrey,
                      onPressed: () => _showSettings(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _SettingsDialog(),
    );
  }

  void _showShop(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _ShopDialog(),
    );
  }

  void _showStats(BuildContext context, GameState state) {
    showDialog(
      context: context,
      builder: (context) => _StatsDialog(state: state),
    );
  }
}

class _StatInfo extends StatelessWidget {
  const _StatInfo({required this.title, required this.value, this.icon});

  final String title;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.amber, size: 16),
              const SizedBox(width: 4),
            ],
            Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsDialog extends ConsumerWidget {
  const _SettingsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);
    final notifier = ref.read(gameControllerProvider.notifier);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: GlassBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'SETTINGS',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.accent),
              ),
              const Divider(color: Colors.white24, height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Volume'),
                  Row(
                    children: [
                      Icon(state.soundVolume == 0 ? Icons.volume_off : Icons.volume_up, size: 18),
                      SizedBox(
                        width: 120,
                        child: Slider(
                          value: state.soundVolume,
                          onChanged: notifier.setVolume,
                          min: 0,
                          max: 1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SwitchListTile(
                title: const Text('Screen Shake', style: TextStyle(fontSize: 14)),
                value: state.screenShakeEnabled,
                onChanged: (_) => notifier.toggleShake(),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Difficulty'),
                  DropdownButton<Difficulty>(
                    value: state.difficulty,
                    dropdownColor: Colors.grey[900],
                    items: Difficulty.values.map((d) {
                      return DropdownMenuItem(
                        value: d,
                        child: Text(d.name.toUpperCase(), style: const TextStyle(fontSize: 12)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) notifier.selectDifficulty(val);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              RetroButton(
                text: 'CLOSE',
                color: Colors.blueGrey,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopDialog extends ConsumerWidget {
  const _ShopDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);
    final notifier = ref.read(gameControllerProvider.notifier);

    final skinCosts = {
      BirdSkin.classic: 0,
      BirdSkin.red: 20,
      BirdSkin.blue: 40,
      BirdSkin.golden: 80,
      BirdSkin.cyber: 150,
    };

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: GlassBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('BIRD SHOP', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.accent)),
                  Row(
                    children: [
                      const Icon(Icons.monetization_on, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text('${state.coins}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
              const Divider(color: Colors.white24, height: 20),
              SizedBox(
                height: 240,
                child: ListView(
                  shrinkWrap: true,
                  children: BirdSkin.values.map((skin) {
                    final unlocked = state.unlockedSkins.contains(skin);
                    final selected = state.selectedSkin == skin;
                    final cost = skinCosts[skin] ?? 0;

                    return Card(
                      color: selected ? Colors.amber.withOpacity(0.15) : Colors.white10,
                      child: ListTile(
                        leading: _SkinPreview(skin: skin),
                        title: Text(skin.name.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(unlocked ? 'Unlocked' : '$cost Coins', style: TextStyle(color: unlocked ? Colors.green : Colors.amber, fontSize: 12)),
                        trailing: RetroButton(
                          height: 32,
                          text: selected
                              ? 'ACTIVE'
                              : (unlocked ? 'EQUIP' : 'BUY'),
                          color: selected
                              ? Colors.green
                              : (unlocked ? AppColors.secondary : AppColors.accent),
                          onPressed: () {
                            if (unlocked) {
                              notifier.selectSkin(skin);
                            } else {
                              if (notifier.unlockSkin(skin, cost)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Unlocked ${skin.name.toUpperCase()}!')),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Not enough coins!')),
                                );
                              }
                            }
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              RetroButton(
                text: 'CLOSE',
                color: Colors.blueGrey,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkinPreview extends StatelessWidget {
  const _SkinPreview({required this.skin});

  final BirdSkin skin;

  @override
  Widget build(BuildContext context) {
    Color primaryColor;
    switch (skin) {
      case BirdSkin.classic:
        primaryColor = Colors.yellow;
        break;
      case BirdSkin.red:
        primaryColor = Colors.red;
        break;
      case BirdSkin.blue:
        primaryColor = Colors.blue;
        break;
      case BirdSkin.golden:
        primaryColor = Colors.amber;
        break;
      case BirdSkin.cyber:
        primaryColor = Colors.purple;
        break;
    }
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: primaryColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
    );
  }
}

class _StatsDialog extends ConsumerWidget {
  const _StatsDialog({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: GlassBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('STATISTICS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.accent)),
              const Divider(color: Colors.white24, height: 20),
              _StatRow(label: 'Total Games Played', value: '${state.totalGamesPlayed}'),
              _StatRow(label: 'Total Pipes Passed', value: '${state.totalPipesPassed}'),
              _StatRow(label: 'Total Coins Collected', value: '${state.totalCoinsCollected}'),
              _StatRow(label: 'Total Jumps/Flaps', value: '${state.totalFlaps}'),
              _StatRow(label: 'Achievements Unlocked', value: '${state.achievements.length} / 10'),
              const SizedBox(height: 16),
              RetroButton(
                text: 'ACHIEVEMENTS',
                onPressed: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (context) => const _AchievementsDialog(),
                  );
                },
              ),
              const SizedBox(height: 8),
              RetroButton(
                text: 'CLOSE',
                color: Colors.blueGrey,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _AchievementsDialog extends ConsumerWidget {
  const _AchievementsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);

    final list = {
      'first_flight': {'name': 'First Flight', 'desc': 'Score your first point'},
      'bronze_wing': {'name': 'Bronze Wing', 'desc': 'Reach a score of 10'},
      'silver_wing': {'name': 'Silver Wing', 'desc': 'Reach a score of 25'},
      'gold_wing': {'name': 'Gold Wing', 'desc': 'Reach a score of 50'},
      'legendary_flapper': {'name': 'Legendary Flapper', 'desc': 'Reach a score of 100'},
      'coin_collector': {'name': 'Coin Collector', 'desc': 'Collect a total of 10 coins'},
      'wealthy_bird': {'name': 'Wealthy Bird', 'desc': 'Collect a total of 100 coins'},
      'fashionist': {'name': 'Fashionist', 'desc': 'Unlock all skins'},
      'die_hard': {'name': 'Die Hard', 'desc': 'Play a total of 50 games'},
    };

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: GlassBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('ACHIEVEMENTS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.accent)),
              const Divider(color: Colors.white24, height: 20),
              SizedBox(
                height: 240,
                child: ListView(
                  children: list.entries.map((entry) {
                    final unlocked = state.achievements.contains(entry.key);
                    return Card(
                      color: unlocked ? Colors.green.withOpacity(0.15) : Colors.white10,
                      child: ListTile(
                        leading: Icon(
                          unlocked ? Icons.emoji_events : Icons.lock,
                          color: unlocked ? Colors.amber : Colors.grey,
                        ),
                        title: Text(entry.value['name']!, style: TextStyle(fontWeight: FontWeight.bold, decoration: unlocked ? null : TextDecoration.lineThrough)),
                        subtitle: Text(entry.value['desc']!, style: const TextStyle(fontSize: 11, color: Colors.white70)),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              RetroButton(
                text: 'CLOSE',
                color: Colors.blueGrey,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountdownOverlay extends ConsumerStatefulWidget {
  const _CountdownOverlay();

  @override
  ConsumerState<_CountdownOverlay> createState() => _CountdownOverlayState();
}

class _CountdownOverlayState extends ConsumerState<_CountdownOverlay> {
  int _count = 3;

  @override
  void initState() {
    super.initState();
    _startCount();
  }

  void _startCount() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _count--;
      });
      if (_count > 0) {
        _startCount();
      } else {
        ref.read(gameControllerProvider.notifier).startPlaying();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black45,
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
            child: Text(
              _count > 0 ? '$_count' : 'GO!',
              key: ValueKey<int>(_count),
              style: const TextStyle(
                fontSize: 96,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: [
                  Shadow(color: Colors.black87, blurRadius: 10, offset: Offset(3, 3)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TutorialOverlay extends StatelessWidget {
  const _TutorialOverlay();

  @override
  Widget build(BuildContext context) {
    return const Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.touch_app, color: Colors.white, size: 36),
                  SizedBox(height: 8),
                  Text(
                    'TAP TO FLAP',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Avoid the pipes & collect coins!',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HudOverlay extends ConsumerWidget {
  const _HudOverlay({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SCORE: ${state.score}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(2, 2))],
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.monetization_on, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${state.coins}',
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      shadows: [Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(1.5, 1.5))],
                    ),
                  ),
                ],
              ),
              Text(
                'DIFFICULTY: ${state.difficulty.name.toUpperCase()}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
                ),
              ),
            ],
          ),
          if (state.activePowerUp != 'none')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: state.activePowerUp == 'shield'
                      ? Colors.blue
                      : (state.activePowerUp == 'shrink' ? Colors.green : Colors.purple),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    state.activePowerUp == 'shield'
                        ? Icons.shield
                        : (state.activePowerUp == 'shrink' ? Icons.zoom_in : Icons.radar),
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${state.powerUpDurationLeft.toStringAsFixed(1)}s',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
            ),
          IconButton(
            onPressed: () {
              ref.read(gameControllerProvider.notifier).toggleMute();
            },
            icon: Icon(
              state.muted ? Icons.volume_off : Icons.volume_up,
              color: Colors.white,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

class _GameOverOverlay extends ConsumerWidget {
  const _GameOverOverlay({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(gameControllerProvider.notifier);
    
    List<Color> medalColors = [Colors.grey, Colors.blueGrey];
    String medalName = 'NO MEDAL';
    if (state.score >= 50) {
      medalColors = AppColors.medalPlatinum;
      medalName = 'PLATINUM';
    } else if (state.score >= 25) {
      medalColors = AppColors.medalGold;
      medalName = 'GOLD';
    } else if (state.score >= 10) {
      medalColors = AppColors.medalSilver;
      medalName = 'SILVER';
    } else if (state.score >= 3) {
      medalColors = AppColors.medalBronze;
      medalName = 'BRONZE';
    }

    return Positioned.fill(
      child: Container(
        color: Colors.black87,
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: GlassBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'GAME OVER',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                        shadows: [Shadow(color: Colors.black, blurRadius: 6, offset: Offset(2, 2))],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Score', style: TextStyle(color: Colors.white54, fontSize: 13)),
                              Text('${state.score}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Best Score', style: TextStyle(color: Colors.white54, fontSize: 13)),
                              Text('${state.bestScore}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.accent)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (state.score >= 3) ...[
                      const Text('MEDAL EARNED', style: TextStyle(fontSize: 10, color: Colors.white54, letterSpacing: 1.5)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: medalColors),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(2, 2))],
                        ),
                        child: Text(
                          medalName,
                          style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 14, letterSpacing: 1),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (state.coins >= 15) ...[
                      RetroButton(
                        text: 'REVIVE (15 Coins)',
                        color: Colors.purple,
                        onPressed: () => notifier.revive(),
                      ),
                      const SizedBox(height: 12),
                    ],
                    RetroButton(
                      text: 'RESTART',
                      color: AppColors.accent,
                      onPressed: () {
                        notifier.restart();
                      },
                    ),
                    const SizedBox(height: 12),
                    RetroButton(
                      text: 'MAIN MENU',
                      color: Colors.blueGrey,
                      onPressed: () {
                        notifier.goToMenu();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AchievementToastListener extends ConsumerStatefulWidget {
  const _AchievementToastListener();

  @override
  ConsumerState<_AchievementToastListener> createState() => _AchievementToastListenerState();
}

class _AchievementToastListenerState extends ConsumerState<_AchievementToastListener> {
  String? _newAchievement;
  Timer? _dismissTimer;

  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<GameState>(gameControllerProvider, (previous, next) {
      if (previous != null) {
        final newAchievements = next.achievements.where((e) => !previous.achievements.contains(e));
        if (newAchievements.isNotEmpty) {
          _showToast(newAchievements.first);
        }
      }
    });

    if (_newAchievement == null) return const SizedBox.shrink();

    final map = {
      'first_flight': 'First Flight',
      'bronze_wing': 'Bronze Wing',
      'silver_wing': 'Silver Wing',
      'gold_wing': 'Gold Wing',
      'legendary_flapper': 'Legendary Flapper',
      'coin_collector': 'Coin Collector',
      'wealthy_bird': 'Wealthy Bird',
      'fashionist': 'Fashionist',
      'die_hard': 'Die Hard',
    };
    final dispName = map[_newAchievement] ?? 'New Achievement';

    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFBBF24), Color(0xFFD97706)]),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(2, 4))],
            border: Border.all(color: Colors.white38, width: 1.5),
          ),
          child: Row(
            children: [
              const Icon(Icons.emoji_events, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('ACHIEVEMENT UNLOCKED!', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    Text(dispName, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showToast(String achId) {
    _dismissTimer?.cancel();
    setState(() {
      _newAchievement = achId;
    });
    _dismissTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _newAchievement = null;
        });
      }
    });
  }
}
