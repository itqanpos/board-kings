import 'package:audioplayers/audioplayers.dart';

enum GameSoundEffect {
  diceRoll('audio/sfx/dice_roll.wav'),
  pieceMove('audio/sfx/piece_move.wav'),
  tilePlace('audio/sfx/tile_place.wav'),
  tileDraw('audio/sfx/tile_draw.wav'),
  victory('audio/sfx/victory.wav');

  const GameSoundEffect(this.assetPath);

  final String assetPath;
}

class GameAudio {
  GameAudio._();

  static final AudioPlayer _player = AudioPlayer();
  static Future<void>? _playerModeSetup;

  static Future<void> play(GameSoundEffect effect) async {
    try {
      _playerModeSetup ??= _player.setPlayerMode(PlayerMode.lowLatency);
      await _playerModeSetup;
      await _player.stop();
      await _player.play(AssetSource(effect.assetPath), volume: 0.78);
    } catch (_) {
      // Audio is an enhancement; playback failures must not interrupt a match.
    }
  }
}
