import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

// Riverpod providers for global access
final audioHandlerProvider = Provider<AudioHandler>((ref) => throw UnimplementedError());
final audioPlayerProvider = Provider<AudioPlayer>((ref) => throw UnimplementedError());

// Initialize AudioService and return a custom handler
Future<AudioHandler> initAudioServiceHandler() async {
  final handler = await AudioService.init(
    builder: () => _RetroAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.retroplay.audio',
      androidNotificationChannelName: 'ReTROPlay',
      androidNotificationOngoing: false,
      androidStopForegroundOnPause: true,
      preloadArtwork: true,
    ),
  );
  return handler;
}

class _RetroAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  Timer? _pauseShutdownTimer;

  _RetroAudioHandler() {
    // Propagate playback state
    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);

    // Auto-stop after 30s paused to free resources
    _player.playerStateStream.listen((state) {
      final isPlaying = state.playing;
      final isPaused = !isPlaying && state.processingState == ProcessingState.ready;
      if (isPlaying) {
        _cancelShutdownTimer();
      } else if (isPaused) {
        _startShutdownCountdown();
      }
    });
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        _player.playing ? MediaControl.pause : MediaControl.play,
        MediaControl.stop,
        MediaControl.skipToNext,
      ],
      androidCompactActionIndices: const [1, 2, 3],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _player.currentIndex,
    );
  }

  // Public control APIs
  @override
  Future<void> play() async {
    _cancelShutdownTimer();
    await _player.play();
  }

  @override
  Future<void> pause() async {
    await _player.pause();
    _startShutdownCountdown();
  }

  @override
  Future<void> stop() async {
    _cancelShutdownTimer();
    await _player.stop();
    await _shutdownService();
  }

  @override
  Future<void> addQueueItem(MediaItem mediaItem) async {
    final existing = queue.value;
    final updated = [...existing, mediaItem];
    queue.add(updated);
  }

  // Manage lifecycle: stop service fully when inactive
  void _startShutdownCountdown() {
    _pauseShutdownTimer?.cancel();
    _pauseShutdownTimer = Timer(const Duration(seconds: 30), () async {
      if (!_player.playing) {
        await _shutdownService();
      }
    });
  }

  void _cancelShutdownTimer() {
    _pauseShutdownTimer?.cancel();
    _pauseShutdownTimer = null;
  }

  Future<void> _shutdownService() async {
    try {
      await _player.dispose();
    } finally {
      // Signal platform to stop the foreground service entirely
      await super.stop();
    }
  }
}


