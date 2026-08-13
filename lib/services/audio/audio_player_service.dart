import 'dart:async';
import 'package:just_audio/just_audio.dart';
import '../../data/models/song_model.dart';

enum RepeatState { off, repeatAll, repeatOne }

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();

  SongModel? _currentSong;
  List<SongModel> _queue = [];
  int _currentIndex = -1;

  bool _isShuffleEnabled = false;
  RepeatState _repeatState = RepeatState.off;

  // Stream Controllers
  final _songController = StreamController<SongModel?>.broadcast();
  final _queueController = StreamController<List<SongModel>>.broadcast();

  Stream<SongModel?> get currentSongStream => _songController.stream;
  Stream<List<SongModel>> get queueStream => _queueController.stream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  SongModel? get currentSong => _currentSong;
  List<SongModel> get queue => List.unmodifiable(_queue);
  bool get isPlaying => _player.isPlaying;
  bool get isShuffleEnabled => _isShuffleEnabled;
  RepeatState get repeatState => _repeatState;
  Duration get currentPosition => _player.position;

  AudioPlayerService() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _handleTrackCompleted();
      }
    });
  }

  Future<void> playSong(SongModel song, {List<SongModel>? newQueue}) async {
    if (newQueue != null && newQueue.isNotEmpty) {
      _queue = List.from(newQueue);
      _queueController.add(_queue);
    } else if (!_queue.any((s) => s.id == song.id)) {
      _queue.add(song);
      _queueController.add(_queue);
    }

    _currentIndex = _queue.indexWhere((s) => s.id == song.id);
    if (_currentIndex == -1) _currentIndex = 0;

    _currentSong = song;
    _songController.add(_currentSong);

    try {
      if (song.localFilePath != null && song.localFilePath!.isNotEmpty) {
        await _player.setFilePath(song.localFilePath!);
      } else {
        // Fallback for sample/demo tracks
        await _player.setUrl('https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3');
      }
      await _player.play();
    } catch (e) {
      // Gracefully handle unplayable local source
      await _player.pause();
    }
  }

  Future<void> play() async {
    await _player.play();
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> skipToNext() async {
    if (_queue.isEmpty) return;
    if (_isShuffleEnabled) {
      _currentIndex = (_currentIndex + 1) % _queue.length;
    } else if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
    } else {
      _currentIndex = 0; // Wrap around
    }
    await playSong(_queue[_currentIndex]);
  }

  Future<void> skipToPrevious() async {
    if (_queue.isEmpty) return;
    if (_player.position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    if (_currentIndex > 0) {
      _currentIndex--;
    } else {
      _currentIndex = _queue.length - 1;
    }
    await playSong(_queue[_currentIndex]);
  }

  void toggleShuffle() {
    _isShuffleEnabled = !_isShuffleEnabled;
  }

  void toggleRepeat() {
    if (_repeatState == RepeatState.off) {
      _repeatState = RepeatState.repeatAll;
    } else if (_repeatState == RepeatState.repeatAll) {
      _repeatState = RepeatState.repeatOne;
    } else {
      _repeatState = RepeatState.off;
    }
  }

  void addToQueue(SongModel song) {
    _queue.add(song);
    _queueController.add(_queue);
  }

  void reorderQueue(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = _queue.removeAt(oldIndex);
    _queue.insert(newIndex, item);
    _queueController.add(_queue);
  }

  void _handleTrackCompleted() {
    if (_repeatState == RepeatState.repeatOne && _currentSong != null) {
      seek(Duration.zero);
      play();
    } else {
      skipToNext();
    }
  }

  Future<void> dispose() async {
    await _player.dispose();
    await _songController.close();
    await _queueController.close();
  }
}
