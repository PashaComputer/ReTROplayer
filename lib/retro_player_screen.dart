import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'audio_handler.dart';
import 'filter_menu.dart';
import 'retro_visualizer.dart';

class RetroPlayerScreen extends ConsumerStatefulWidget {
  const RetroPlayerScreen({super.key});

  @override
  ConsumerState<RetroPlayerScreen> createState() => _RetroPlayerScreenState();
}

class _RetroPlayerScreenState extends ConsumerState<RetroPlayerScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  bool _showVisualizer = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audioPlayer = ref.watch(audioPlayerProvider);
    final isPlaying = audioPlayer.playing;

    if (!isPlaying) {
      _spinController.stop();
    } else {
      if (!_spinController.isAnimating) _spinController.repeat();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ReTROPlay'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () async {
              await showModalBottomSheet(
                context: context,
                useSafeArea: true,
                backgroundColor: Colors.black,
                builder: (_) => const FilterMenu(),
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: () => setState(() => _showVisualizer = !_showVisualizer),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: _showVisualizer
                        ? RetroVisualizer(key: const ValueKey('visualizer'))
                        : RotationTransition(
                            key: const ValueKey('vinyl'),
                            turns: _spinController,
                            child: Container(
                              width: 240,
                              height: 240,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const SweepGradient(colors: [
                                  Color(0xFF00FFFF),
                                  Color(0xFFFF00FF),
                                  Color(0xFF7B2CBF),
                                  Color(0xFF00FFFF),
                                ]),
                                boxShadow: [
                                  BoxShadow(color: Colors.cyanAccent.withOpacity(0.4), blurRadius: 24, spreadRadius: 4),
                                ],
                              ),
                              child: Center(
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(color: Colors.pinkAccent.withOpacity(0.6), blurRadius: 16, spreadRadius: 2),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _GlowingProgressBar(player: audioPlayer),
            const SizedBox(height: 24),
            _ControlsRow(player: audioPlayer),
          ],
        ),
      ),
    );
  }
}

class _GlowingProgressBar extends StatelessWidget {
  const _GlowingProgressBar({required this.player});
  final AudioPlayer player;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration?>
        (
      stream: player.durationStream,
      builder: (context, snapshot) {
        final duration = snapshot.data ?? Duration.zero;
        return StreamBuilder<Duration>(
          stream: player.positionStream,
          builder: (context, posSnap) {
            final pos = posSnap.data ?? Duration.zero;
            final progress = duration.inMilliseconds == 0 ? 0.0 : pos.inMilliseconds / duration.inMilliseconds;
            return Container(
              height: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(colors: [Color(0xFF00FFFF), Color(0xFFFF00FF)]),
                boxShadow: const [
                  BoxShadow(color: Color(0x8800FFFF), blurRadius: 12, spreadRadius: 1),
                  BoxShadow(color: Color(0x88FF00FF), blurRadius: 12, spreadRadius: 1),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.black,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF7B2CBF)),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ControlsRow extends ConsumerWidget {
  const _ControlsRow({required this.player});
  final AudioPlayer player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _NeonButton(icon: Icons.skip_previous, onTap: () => player.seekToPrevious()),
        StreamBuilder<bool>(
          stream: player.playingStream,
          initialData: player.playing,
          builder: (context, snap) {
            final playing = snap.data ?? false;
            return _NeonButton(
              icon: playing ? Icons.pause : Icons.play_arrow,
              onTap: () => playing ? player.pause() : player.play(),
              big: true,
            );
          },
        ),
        _NeonButton(icon: Icons.skip_next, onTap: () => player.seekToNext()),
      ],
    );
  }
}

class _NeonButton extends StatelessWidget {
  const _NeonButton({required this.icon, required this.onTap, this.big = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final size = big ? 84.0 : 64.0;
    return InkWell(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.cyanAccent.withOpacity(0.6), blurRadius: 24, spreadRadius: 2),
            BoxShadow(color: Colors.pinkAccent.withOpacity(0.4), blurRadius: 12, spreadRadius: 1),
          ],
          border: Border.all(color: const Color(0xFF00FFFF), width: 2),
        ),
        child: Icon(icon, color: const Color(0xFFFF00FF), size: big ? 40 : 28),
      ),
    );
  }
}


