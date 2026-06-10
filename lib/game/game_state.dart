enum GamePhase { menu, countdown, ready, playing, gameOver }
enum Difficulty { easy, medium, hard }
enum BirdSkin { classic, red, blue, golden, cyber }

class GameState {
  const GameState({
    required this.phase,
    required this.score,
    required this.bestScore,
    required this.muted,
    required this.showTutorial,
    required this.coins,
    required this.selectedSkin,
    required this.unlockedSkins,
    required this.difficulty,
    required this.screenShakeEnabled,
    required this.soundVolume,
    required this.totalGamesPlayed,
    required this.totalPipesPassed,
    required this.totalCoinsCollected,
    required this.totalFlaps,
    required this.achievements,
    required this.activePowerUp,
    required this.powerUpDurationLeft,
  });

  final GamePhase phase;
  final int score;
  final int bestScore;
  final bool muted;
  final bool showTutorial;
  final int coins;
  final BirdSkin selectedSkin;
  final List<BirdSkin> unlockedSkins;
  final Difficulty difficulty;
  final bool screenShakeEnabled;
  final double soundVolume;
  
  final int totalGamesPlayed;
  final int totalPipesPassed;
  final int totalCoinsCollected;
  final int totalFlaps;
  final List<String> achievements;
  
  final String activePowerUp; // 'none', 'shield', 'shrink', 'magnet'
  final double powerUpDurationLeft;

  GameState copyWith({
    GamePhase? phase,
    int? score,
    int? bestScore,
    bool? muted,
    bool? showTutorial,
    int? coins,
    BirdSkin? selectedSkin,
    List<BirdSkin>? unlockedSkins,
    Difficulty? difficulty,
    bool? screenShakeEnabled,
    double? soundVolume,
    int? totalGamesPlayed,
    int? totalPipesPassed,
    int? totalCoinsCollected,
    int? totalFlaps,
    List<String>? achievements,
    String? activePowerUp,
    double? powerUpDurationLeft,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      score: score ?? this.score,
      bestScore: bestScore ?? this.bestScore,
      muted: muted ?? this.muted,
      showTutorial: showTutorial ?? this.showTutorial,
      coins: coins ?? this.coins,
      selectedSkin: selectedSkin ?? this.selectedSkin,
      unlockedSkins: unlockedSkins ?? this.unlockedSkins,
      difficulty: difficulty ?? this.difficulty,
      screenShakeEnabled: screenShakeEnabled ?? this.screenShakeEnabled,
      soundVolume: soundVolume ?? this.soundVolume,
      totalGamesPlayed: totalGamesPlayed ?? this.totalGamesPlayed,
      totalPipesPassed: totalPipesPassed ?? this.totalPipesPassed,
      totalCoinsCollected: totalCoinsCollected ?? this.totalCoinsCollected,
      totalFlaps: totalFlaps ?? this.totalFlaps,
      achievements: achievements ?? this.achievements,
      activePowerUp: activePowerUp ?? this.activePowerUp,
      powerUpDurationLeft: powerUpDurationLeft ?? this.powerUpDurationLeft,
    );
  }

  static GameState initial({required int bestScore}) {
    return GameState(
      phase: GamePhase.menu,
      score: 0,
      bestScore: bestScore,
      muted: false,
      showTutorial: true,
      coins: 0,
      selectedSkin: BirdSkin.classic,
      unlockedSkins: const [BirdSkin.classic],
      difficulty: Difficulty.medium,
      screenShakeEnabled: true,
      soundVolume: 0.8,
      totalGamesPlayed: 0,
      totalPipesPassed: 0,
      totalCoinsCollected: 0,
      totalFlaps: 0,
      achievements: const [],
      activePowerUp: 'none',
      powerUpDurationLeft: 0.0,
    );
  }
}
