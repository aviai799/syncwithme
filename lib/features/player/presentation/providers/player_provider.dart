import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../../../../services/audio/audio_player_service.dart';
import '../../../../data/models/song_model.dart';
import '../../music/presentation/providers/music_provider.dart';

class PlayerProvider extends ChangeNotifier {
  final AudioPlayerService _audioService;
  final MusicProvider _musicProvider;

  PlayerProvider(this._audioService, this._musicProvider) {
    _init();
  }

  SongModel? _currentSong;
  List<SongModel> _queue = [];
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  SongModel? get currentSong => _currentSong;
  List<SongModel> get queue => _queue;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;

  bool get isShuffleEnabled => _audioService.isShuffleEnabled;
  RepeatState get repeatState => _audioService.repeatState;

  void _init() {
    _audioService.currentSongStream.listen((song) {
      _currentSong = song;
      if (song != null) {
        _musicProvider.addRecentlyPlayed(song);
      }
      notifyListeners();
    });

    _audioService.queueStream.listen((queueList) {
      _queue = queueList;
      notifyListeners();
    });

    _audioService.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      notifyListeners();
    });

    _audioService.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });

    _audioService.durationStream.listen((dur) {
      _duration = dur ?? Duration.zero;
      notifyListeners();
    });
  }

  Future<void> playSong(SongModel song, {List<SongModel>? queue}) async {
    await _audioService.playSong(song, newQueue: queue);
  }

  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await _audioService.pause();
    } else {
      await _audioService.play();
    }
  }

  Future<void> seek(Duration pos) async {
    await _audioService.seek(pos);
  }

  Future<void> skipNext() async {
    await _audioService.skipToNext();
  }

  Future<void> skipPrevious() async {
    await _audioService.skipToPrevious();
  }

  void toggleShuffle() {
    _audioService.toggleShuffle();
    notifyListeners();
  }

  void toggleRepeat() {
    _audioService.toggleRepeat();
    notifyListeners();
  }

  void addToQueue(SongModel song) {
    _audioService.addToQueue(song);
    notifyListeners();
  }

  void reorderQueue(int oldIndex, int newIndex) {
    _audioService.reorderQueue(oldIndex, newIndex);
    notifyListeners();
  }
}
