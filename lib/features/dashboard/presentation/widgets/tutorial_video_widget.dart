import 'dart:async';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/section_card.dart';

/// In-app tutorial video player. Sharing is intentionally not exposed —
/// chewie's options menu is left at its defaults (play speed/subtitles
/// only) with no share action wired up.
class TutorialVideoWidget extends StatefulWidget {
  const TutorialVideoWidget({super.key});

  @override
  State<TutorialVideoWidget> createState() => _TutorialVideoWidgetState();
}

class _TutorialVideoWidgetState extends State<TutorialVideoWidget> {
  static const _videoUrl =
      'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4';

  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _hasError = false;
  bool _isLoading = true;
  bool _wasFullScreen = false;
  int _playerKey = 0;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final controller = VideoPlayerController.networkUrl(Uri.parse(_videoUrl));
    try {
      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _videoController = controller;
        _chewieController = ChewieController(
          videoPlayerController: controller,
          autoPlay: false,
          looping: false,
          allowFullScreen: true,
          allowMuting: false,
          allowPlaybackSpeedChanging: false,
          showOptions: false,
          customControls: const _VideoControls(),
          errorBuilder: (context, errorMessage) => _buildErrorState(),
        )..addListener(_handleFullScreenChange);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  /// Workaround for chewie leaving the video texture blank after returning
  /// from fullscreen: force the player widget to rebuild with a new key,
  /// which re-attaches the texture.
  void _handleFullScreenChange() {
    final isFullScreen = _chewieController?.isFullScreen ?? false;
    if (_wasFullScreen && !isFullScreen && mounted) {
      setState(() => _playerKey++);
    }
    _wasFullScreen = isFullScreen;
  }

  @override
  void dispose() {
    _chewieController?.removeListener(_handleFullScreenChange);
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildPlayer(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayer() {
    if (_isLoading) {
      return const ColoredBox(
        color: AppColors.black,
        child: Center(child: CircularProgressIndicator(color: AppColors.white)),
      );
    }
    if (_hasError || _chewieController == null) {
      return _buildErrorState();
    }
    return Chewie(key: ValueKey(_playerKey), controller: _chewieController!);
  }

  Widget _buildErrorState() {
    return ColoredBox(
      color: AppColors.grey,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.darkGrey,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text('Unable to load tutorial video', style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}

/// Minimal Chewie controls: only a center play/pause toggle and a
/// fullscreen button — no seek, duration, mute, or options menu.
class _VideoControls extends StatefulWidget {
  const _VideoControls();

  @override
  State<_VideoControls> createState() => _VideoControlsState();
}

class _VideoControlsState extends State<_VideoControls> {
  bool _showControls = true;
  Timer? _hideTimer;

  ChewieController? _chewieController;
  late VideoPlayerController _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final chewieController = ChewieController.of(context);
    if (_chewieController != chewieController) {
      if (_chewieController != null) {
        _controller.removeListener(_onUpdate);
      }
      _chewieController = chewieController;
      _controller = chewieController.videoPlayerController;
      _controller.addListener(_onUpdate);
    }
  }

  @override
  void initState() {
    super.initState();
    _startHideTimer();
  }

  @override
  void dispose() {
    _controller.removeListener(_onUpdate);
    _hideTimer?.cancel();
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  void _playPause() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
      _startHideTimer();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = _controller.value.isPlaying;
    return GestureDetector(
      onTap: _toggleControls,
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 250),
        child: ColoredBox(
          color: Colors.black26,
          child: Stack(
            children: [
              Center(
                child: IconButton(
                  iconSize: 48,
                  color: Colors.white,
                  icon: Icon(
                    isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  ),
                  onPressed: _playPause,
                ),
              ),
              Positioned(
                right: 4,
                bottom: 4,
                child: IconButton(
                  color: Colors.white,
                  icon: Icon(
                    _chewieController!.isFullScreen
                        ? Icons.fullscreen_exit
                        : Icons.fullscreen,
                  ),
                  onPressed: () => _chewieController!.toggleFullScreen(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
