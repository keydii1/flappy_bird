import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game_audio.dart';
import 'game_state.dart';

const _bestScoreKey = 'bestScore';
const _coinsKey = 'coins';
const _skinsKey = 'unlockedSkins';
const _selectedSkinKey = 'selectedSkin';
const _difficultyKey = 'difficulty';
const _shakeKey = 'screenShake';
const _volumeKey = 'soundVolume';
const _totalGamesKey = 'totalGames';
const _totalPipesKey = 'totalPipes';
const _totalCoinsKey = 'totalCoins';
const _totalFlapsKey = 'totalFlaps';
const _achievementsKey = 'achievements';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main.');
});

final gameAudioProvider = Provider<GameAudio>((ref) {
  throw UnimplementedError('GameAudio must be overridden in main.');
});

final gameControllerProvider = StateNotifierProvider<GameController, GameState>(
  (ref) => GameController(
    ref.read(sharedPreferencesProvider),
    ref.read(gameAudioProvider),
  ),
);

class GameController extends StateNotifier<GameState> {
  GameController(this._prefs, this._audio)
    : super(GameState.initial(bestScore: 0)) {
    _loadFromPrefs();
  }

  final SharedPreferences _prefs;
  final GameAudio _audio;

  GameState get snapshot => state;

  void _loadFromPrefs() {
    final bestScore = _prefs.getInt(_bestScoreKey) ?? 0;
    final coins = _prefs.getInt(_coinsKey) ?? 0;
    
    final skinStrings = _prefs.getStringList(_skinsKey) ?? ['classic'];
    final unlockedSkins = skinStrings
        .map((s) => BirdSkin.values.firstWhere((e) => e.name == s, orElse: () => BirdSkin.classic))
        .toList();
        
    final selectedSkinStr = _prefs.getString(_selectedSkinKey) ?? 'classic';
    final selectedSkin = BirdSkin.values.firstWhere((e) => e.name == selectedSkinStr, orElse: () => BirdSkin.classic);
    
    final diffStr = _prefs.getString(_difficultyKey) ?? 'medium';
    final difficulty = Difficulty.values.firstWhere((e) => e.name == diffStr, orElse: () => Difficulty.medium);
    
    final shake = _prefs.getBool(_shakeKey) ?? true;
    final volume = _prefs.getDouble(_volumeKey) ?? 0.8;
    
    final totalGames = _prefs.getInt(_totalGamesKey) ?? 0;
    final totalPipes = _prefs.getInt(_totalPipesKey) ?? 0;
    final totalCoins = _prefs.getInt(_totalCoinsKey) ?? 0;
    final totalFlaps = _prefs.getInt(_totalFlapsKey) ?? 0;
    final achievements = _prefs.getStringList(_achievementsKey) ?? [];

    state = state.copyWith(
      bestScore: bestScore,
      coins: coins,
      unlockedSkins: unlockedSkins,
      selectedSkin: selectedSkin,
      difficulty: difficulty,
      screenShakeEnabled: shake,
      soundVolume: volume,
      totalGamesPlayed: totalGames,
      totalPipesPassed: totalPipes,
      totalCoinsCollected: totalCoins,
      totalFlaps: totalFlaps,
      achievements: achievements,
    );
  }

  void startGame() {
    state = state.copyWith(
      phase: GamePhase.countdown,
      score: 0,
      showTutorial: true,
      activePowerUp: 'none',
      powerUpDurationLeft: 0.0,
    );
  }

  void startPlaying() {
    state = state.copyWith(
      phase: GamePhase.playing,
      showTutorial: false,
      totalGamesPlayed: state.totalGamesPlayed + 1,
    );
    _prefs.setInt(_totalGamesKey, state.totalGamesPlayed);
    _checkAchievements();
  }

  void addScore() {
    final nextScore = state.score + 1;
    var nextBest = state.bestScore;

    if (nextScore > state.bestScore) {
      nextBest = nextScore;
      _prefs.setInt(_bestScoreKey, nextBest);
    }

    state = state.copyWith(
      score: nextScore,
      bestScore: nextBest,
      totalPipesPassed: state.totalPipesPassed + 1,
    );
    _prefs.setInt(_totalPipesKey, state.totalPipesPassed);
    
    _playScore();
    _checkAchievements();
  }

  void addCoin() {
    final nextCoins = state.coins + 1;
    final totalCollected = state.totalCoinsCollected + 1;
    state = state.copyWith(
      coins: nextCoins,
      totalCoinsCollected: totalCollected,
    );
    _prefs.setInt(_coinsKey, nextCoins);
    _prefs.setInt(_totalCoinsKey, totalCollected);
    
    if (_audio.ready && !state.muted) {
      _audio.playScore(); // Play score sound for coins too
    }
    _checkAchievements();
  }

  void collectPowerUp(String type) {
    state = state.copyWith(
      activePowerUp: type,
      powerUpDurationLeft: 10.0,
    );
  }

  void updatePowerUpDuration(double dt) {
    if (state.activePowerUp != 'none') {
      final left = state.powerUpDurationLeft - dt;
      if (left <= 0) {
        state = state.copyWith(activePowerUp: 'none', powerUpDurationLeft: 0.0);
      } else {
        state = state.copyWith(powerUpDurationLeft: left);
      }
    }
  }

  void incrementFlaps() {
    state = state.copyWith(totalFlaps: state.totalFlaps + 1);
    _prefs.setInt(_totalFlapsKey, state.totalFlaps);
    _checkAchievements();
  }

  void gameOver() {
    if (state.phase == GamePhase.gameOver) {
      return;
    }
    state = state.copyWith(
      phase: GamePhase.gameOver,
      activePowerUp: 'none',
      powerUpDurationLeft: 0.0,
    );
  }

  void spendCoins(int amount) {
    if (state.coins >= amount) {
      final nextCoins = state.coins - amount;
      state = state.copyWith(coins: nextCoins);
      _prefs.setInt(_coinsKey, nextCoins);
    }
  }

  bool unlockSkin(BirdSkin skin, int cost) {
    if (state.coins >= cost && !state.unlockedSkins.contains(skin)) {
      spendCoins(cost);
      final list = [...state.unlockedSkins, skin];
      state = state.copyWith(unlockedSkins: list);
      _prefs.setStringList(_skinsKey, list.map((e) => e.name).toList());
      _checkAchievements();
      return true;
    }
    return false;
  }

  void selectSkin(BirdSkin skin) {
    if (state.unlockedSkins.contains(skin)) {
      state = state.copyWith(selectedSkin: skin);
      _prefs.setString(_selectedSkinKey, skin.name);
    }
  }

  void selectDifficulty(Difficulty diff) {
    state = state.copyWith(difficulty: diff);
    _prefs.setString(_difficultyKey, diff.name);
  }

  void setVolume(double vol) {
    state = state.copyWith(soundVolume: vol, muted: vol == 0);
    _prefs.setDouble(_volumeKey, vol);
  }

  void toggleShake() {
    final next = !state.screenShakeEnabled;
    state = state.copyWith(screenShakeEnabled: next);
    _prefs.setBool(_shakeKey, next);
  }

  void toggleMute() {
    final next = !state.muted;
    state = state.copyWith(muted: next);
  }

  void restart() {
    startGame();
  }

  void goToMenu() {
    state = state.copyWith(
      phase: GamePhase.menu,
      score: 0,
      activePowerUp: 'none',
      powerUpDurationLeft: 0.0,
    );
  }

  void revive() {
    if (state.coins >= 15) {
      spendCoins(15);
      state = state.copyWith(
        phase: GamePhase.ready,
        activePowerUp: 'shield',
        powerUpDurationLeft: 3.0,
      );
    }
  }

  void _checkAchievements() {
    final list = List<String>.from(state.achievements);
    bool added = false;

    void addAch(String id) {
      if (!list.contains(id)) {
        list.add(id);
        added = true;
      }
    }

    if (state.bestScore >= 1) addAch('first_flight');
    if (state.bestScore >= 10) addAch('bronze_wing');
    if (state.bestScore >= 25) addAch('silver_wing');
    if (state.bestScore >= 50) addAch('gold_wing');
    if (state.bestScore >= 100) addAch('legendary_flapper');
    
    if (state.totalCoinsCollected >= 10) addAch('coin_collector');
    if (state.totalCoinsCollected >= 100) addAch('wealthy_bird');
    
    if (state.unlockedSkins.length >= BirdSkin.values.length) addAch('fashionist');
    if (state.totalGamesPlayed >= 50) addAch('die_hard');

    if (added) {
      state = state.copyWith(achievements: list);
      _prefs.setStringList(_achievementsKey, list);
    }
  }

  void playFlapSound() {
    if (!state.muted && _audio.ready) {
      _audio.playFlap();
    }
  }

  void playHitSound() {
    if (!state.muted && _audio.ready) {
      _audio.playHit();
    }
  }

  void _playScore() {
    if (!state.muted && _audio.ready) {
      _audio.playScore();
    }
  }
}
