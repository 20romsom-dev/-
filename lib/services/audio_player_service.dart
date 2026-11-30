import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/audio_models.dart';

class AudioPlayerService extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();

  List<AudioTrack> _queue = [];
  int _currentIndex = -1;
  bool _isLoading = false;
  bool _isShuffle = false;
  LoopMode _loopMode = LoopMode.off;
  String? _errorMessage;

  Timer? _sleepTimer;
  Duration? _sleepRemaining;

  AudioPlayerService() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (_loopMode == LoopMode.one) {
          _player.seek(Duration.zero);
          _player.play();
        } else {
          playNext(autoAdvance: true);
        }
      }
      notifyListeners();
    });
  }

  AudioPlayer get rawPlayer => _player;
  List<AudioTrack> get queue => _queue;
  AudioTrack? get currentTrack =>
      (_currentIndex >= 0 && _currentIndex < _queue.length)
          ? _queue[_currentIndex]
          : null;
  bool get isLoading => _isLoading;
  bool get isPlaying => _player.playing;
  bool get isShuffle => _isShuffle;
  LoopMode get loopMode => _loopMode;
  String? get errorMessage => _errorMessage;
  Duration? get sleepRemaining => _sleepRemaining;

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  Future<bool> playTrack(AudioTrack track, {List<AudioTrack>? playlist}) async {
    if (!track.isPlayable) {
      _errorMessage = 'هذا المقطع غير محمّل بعد — استورد ملفاتك أو أضف رابطاً.';
      notifyListeners();
      return false;
    }

    if (playlist != null && playlist.isNotEmpty) {
      _queue = playlist.where((t) => t.isPlayable).toList();
      _currentIndex = _queue.indexWhere((t) => t.id == track.id);
      if (_currentIndex < 0) {
        _queue.insert(0, track);
        _currentIndex = 0;
      }
    } else {
      _queue = [track];
      _currentIndex = 0;
    }

    return _loadAndPlayCurrent();
  }

  Future<bool> _loadAndPlayCurrent() async {
    final track = currentTrack;
    if (track == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _player.stop();
      if (track.hasOfflineFile && File(track.localPath!).existsSync()) {
        await _player.setFilePath(track.localPath!);
      } else if (track.hasOnlineSource) {
        await _player.setUrl(track.onlineUrl!);
      } else {
        throw Exception('لا يوجد مصدر صوتي متاح');
      }
      _isLoading = false;
      notifyListeners();
      await _player.play();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'تعذر تشغيل المقطع (تأكد من الاتصال أو حمّله أوفلاين)';
      notifyListeners();
      return false;
    }
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
    notifyListeners();
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> playNext({bool autoAdvance = false}) async {
    if (_queue.isEmpty) return;
    if (_isShuffle && _queue.length > 1) {
      _currentIndex = (_currentIndex + 3) % _queue.length;
      await _loadAndPlayCurrent();
      return;
    }
    if (_currentIndex + 1 < _queue.length) {
      _currentIndex++;
      await _loadAndPlayCurrent();
    } else if (_loopMode == LoopMode.all || !autoAdvance) {
      _currentIndex = 0;
      await _loadAndPlayCurrent();
    }
  }

  Future<void> playPrevious() async {
    if (_queue.isEmpty) return;
    if (_player.position.inSeconds > 4) {
      await _player.seek(Duration.zero);
      return;
    }
    if (_currentIndex > 0) {
      _currentIndex--;
    } else {
      _currentIndex = _queue.length - 1;
    }
    await _loadAndPlayCurrent();
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void cycleLoopMode() {
    if (_loopMode == LoopMode.off) {
      _loopMode = LoopMode.all;
    } else if (_loopMode == LoopMode.all) {
      _loopMode = LoopMode.one;
    } else {
      _loopMode = LoopMode.off;
    }
    notifyListeners();
  }

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    if (duration == null) {
      _sleepRemaining = null;
      notifyListeners();
      return;
    }
    _sleepRemaining = duration;
    notifyListeners();
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sleepRemaining == null) {
        timer.cancel();
        return;
      }
      final next = _sleepRemaining! - const Duration(seconds: 1);
      if (next.inSeconds <= 0) {
        timer.cancel();
        _sleepRemaining = null;
        _player.pause();
        notifyListeners();
      } else {
        _sleepRemaining = next;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _player.dispose();
    super.dispose();
  }
}
