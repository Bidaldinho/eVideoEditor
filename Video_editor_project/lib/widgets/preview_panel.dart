import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../models/project_models.dart';
import '../state/editor_state.dart';
import '../theme/app_theme.dart';

class PreviewPanel extends StatefulWidget {
  const PreviewPanel({
    super.key,
    required this.state,
    required this.onSnapshot,
    required this.onFeatureStatus,
    this.mobileLayout = false,
  });

  final EditorState state;
  final VoidCallback onSnapshot;
  final ValueChanged<String> onFeatureStatus;
  final bool mobileLayout;

  @override
  State<PreviewPanel> createState() => _PreviewPanelState();
}

class _PreviewPanelState extends State<PreviewPanel> {
  final GlobalKey<_VideoSurfaceState> _videoSurfaceKey =
      GlobalKey<_VideoSurfaceState>();
  bool _showingFullscreen = false;

  EditorState get state => widget.state;
  VoidCallback get onSnapshot => widget.onSnapshot;
  ValueChanged<String> get onFeatureStatus => widget.onFeatureStatus;

  Future<void> _showFullscreenPreview() async {
    setState(() => _showingFullscreen = true);
    try {
      await showDialog<void>(
        context: context,
        builder: (_) => Dialog(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AspectRatio(
              aspectRatio: state.aspect,
              child: ListenableBuilder(
                listenable: state,
                builder: (context, _) =>
                    _videoSurfaceKey.currentState?.buildFullscreenContent() ??
                    const ColoredBox(color: Colors.black),
              ),
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _showingFullscreen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final totalMs = state.total.inMilliseconds;
        final progress = totalMs == 0
            ? 0.0
            : (state.playhead.inMilliseconds / totalMs).clamp(0.0, 1.0);
        final clip = state.currentVideoClip;
        final media = clip == null
            ? null
            : state.media.where((item) => item.id == clip.mediaId).firstOrNull;
        if (widget.mobileLayout) {
          return ColoredBox(
            color: AppColors.bg,
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: state.aspect,
                      child: _VideoSurface(
                        key: _videoSurfaceKey,
                        state: state,
                        clip: clip,
                        media: media,
                        hideVideoOutput: _showingFullscreen,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Fullscreen preview',
                        onPressed: _showFullscreenPreview,
                        icon: const Icon(Icons.fullscreen_rounded),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: state.playing ? 'Pause' : 'Play',
                        onPressed: state.managePlay,
                        icon: Icon(
                          state.playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Undo',
                        onPressed: state.canUndo ? state.undo : null,
                        icon: const Icon(Icons.undo_rounded),
                      ),
                      IconButton(
                        tooltip: 'Redo',
                        onPressed: state.canRedo ? state.redo : null,
                        icon: const Icon(Icons.redo_rounded),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(
                        timecode(state.playhead),
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 11,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        timecode(state.total),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                  child: Slider(
                    value: progress,
                    onChanged: (value) => state.seek(
                      Duration(milliseconds: (value * totalMs).round()),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return Panel(
          child: Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: constraints.maxWidth < 600
                        ? 600
                        : constraints.maxWidth,
                    child: _AppToolbar(
                      state: state,
                      onSnapshot: onSnapshot,
                      onFeatureStatus: onFeatureStatus,
                      onFullscreen: _showFullscreenPreview,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: state.aspect,
                      child: _VideoSurface(
                        key: _videoSurfaceKey,
                        state: state,
                        clip: clip,
                        media: media,
                        hideVideoOutput: _showingFullscreen,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 5,
                    ),
                    overlayShape: SliderComponentShape.noOverlay,
                    activeTrackColor: AppColors.accent,
                    inactiveTrackColor: AppColors.panelAlt,
                    thumbColor: AppColors.accentSoft,
                  ),
                  child: Slider(
                    value: progress,
                    onChanged: (v) => state.seek(
                      Duration(milliseconds: (v * totalMs).round()),
                    ),
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: constraints.maxWidth < 760
                        ? 760
                        : constraints.maxWidth,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                      child: Row(
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: timecode(state.playhead),
                                  style: const TextStyle(
                                    color: AppColors.accentSoft,
                                  ),
                                ),
                                TextSpan(
                                  text: ' / ${timecode(state.total)}',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            style: const TextStyle(
                              fontSize: 13,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          _AppIcon(
                            Icons.skip_previous_rounded,
                            state.jumpToStart,
                            'Start',
                          ),
                          const SizedBox(width: 18),
                          IconButton(
                            iconSize: 32,
                            color: AppColors.text,
                            onPressed: state.managePlay,
                            icon: Icon(
                              state.playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                          ),
                          const SizedBox(width: 18),
                          _AppIcon(
                            Icons.skip_next_rounded,
                            state.jumpToNextCut,
                            'Next cut',
                          ),
                          _AppIcon(
                            Icons.last_page_rounded,
                            state.jumpToEnd,
                            'End',
                          ),
                          const Spacer(),
                          _AppIcon(
                            Icons.auto_awesome,
                            () => onFeatureStatus('AI Enhance'),
                            'AI Enhance',
                          ),
                          _AppIcon(
                            Icons.volume_up_outlined,
                            () => showVolumeDialog(context, state),
                            'Volume',
                          ),
                          _AppIcon(
                            Icons.photo_camera_outlined,
                            onSnapshot,
                            'Snapshot',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> showVolumeDialog(BuildContext context, EditorState state) async {
    var volume = state.volume;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Export volume'),
          content: Slider(
            value: volume,
            onChanged: (value) {
              setDialogState(() => volume = value);
              state.setVolume(value);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppIcon extends StatelessWidget {
  const _AppIcon(this.icon, this.onTap, this.tooltip);

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    iconSize: 22,
    color: AppColors.text,
    onPressed: onTap,
    icon: Icon(icon),
  );
}

class _AppToolbar extends StatelessWidget {
  const _AppToolbar({
    required this.state,
    required this.onSnapshot,
    required this.onFeatureStatus,
    required this.onFullscreen,
  });

  final EditorState state;
  final VoidCallback onSnapshot;
  final ValueChanged<String> onFeatureStatus;
  final VoidCallback onFullscreen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'AI Enhance',
            iconSize: 16,
            onPressed: () => onFeatureStatus('AI Enhance'),
            icon: const Icon(Icons.auto_awesome, color: AppColors.accentSoft),
          ),
          const SizedBox(width: 8),
          const Text('AI Enhance', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 28),
          PopupMenuButton<String>(
            tooltip: 'Preview resolution',
            color: AppColors.panelAlt,
            onSelected: state.setResolution,
            itemBuilder: (_) => [
              for (final r in EditorState.resolutions)
                PopupMenuItem(value: r, child: Text(r)),
            ],
            child: Row(
              children: [
                Text(state.resolution, style: const TextStyle(fontSize: 13)),
                const Icon(Icons.keyboard_arrow_down, size: 18),
              ],
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Save snapshot',
            onPressed: onSnapshot,
            icon: const Icon(Icons.photo_camera_outlined, size: 18),
          ),
          const SizedBox(width: 22),
          PopupMenuButton<String>(
            tooltip: 'Aspect ratio',
            color: AppColors.panelAlt,
            onSelected: state.setAspect,
            itemBuilder: (_) => [
              for (final a in EditorState.aspects.keys)
                PopupMenuItem(value: a, child: Text(a)),
            ],
            child: Row(
              children: [
                const Icon(Icons.crop_portrait, size: 16),
                const SizedBox(width: 6),
                Text(state.aspectLabel, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(width: 22),
          IconButton(
            tooltip: 'Fullscreen preview',
            onPressed: onFullscreen,
            icon: const Icon(Icons.fullscreen, size: 20),
          ),
        ],
      ),
    );
  }
}

class _VideoSurface extends StatefulWidget {
  const _VideoSurface({
    super.key,
    required this.state,
    required this.clip,
    required this.media,
    required this.hideVideoOutput,
  });

  final EditorState state;
  final TimelineClip? clip;
  final MediaItem? media;
  final bool hideVideoOutput;

  @override
  State<_VideoSurface> createState() => _VideoSurfaceState();
}

class _VideoSurfaceState extends State<_VideoSurface> {
  Player? _player;
  VideoController? _controller;
  String? _loadedPath;
  bool? _wasPlaying;
  bool _syncing = false;
  bool _syncPending = false;
  Object? _playerError;
  double? _lastVolume;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_syncPlayback);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncPlayback());
  }

  @override
  void didUpdateWidget(covariant _VideoSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      oldWidget.state.removeListener(_syncPlayback);
      widget.state.addListener(_syncPlayback);
    }
    if (oldWidget.clip?.id != widget.clip?.id ||
        oldWidget.media?.path != widget.media?.path) {
      _syncPlayback();
    }
  }

  Future<void> _syncPlayback() async {
    if (_syncing) {
      _syncPending = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _syncPending = false;
        await _applyPlaybackState();
      } while (_syncPending);
    } catch (error) {
      if (mounted) setState(() => _playerError = error);
    } finally {
      _syncing = false;
    }
  }

  Future<void> _applyPlaybackState() async {
    final clip = widget.state.currentVideoClip;
    final media = clip == null
        ? null
        : widget.state.media
              .where((item) => item.id == clip.mediaId)
              .firstOrNull;
    if (clip == null || media == null || media.type != MediaType.video) {
      if (_loadedPath != null) {
        _loadedPath = null;
        _wasPlaying = false;
        await _player?.stop();
      }
      return;
    }

    final player = _player ??= Player();
    _controller ??= VideoController(player);
    if (_lastVolume != widget.state.volume) {
      _lastVolume = widget.state.volume;
      await player.setVolume(widget.state.volume * 100);
    }
    final sourcePosition =
        clip.sourceStart +
        (widget.state.playhead >= clip.start
            ? widget.state.playhead - clip.start
            : Duration.zero);
    if (_loadedPath != media.path) {
      _loadedPath = media.path;
      _wasPlaying = widget.state.playing;
      _playerError = null;
      await player.open(Media(media.path), play: widget.state.playing);
      await player.seek(sourcePosition);
      if (mounted) setState(() {});
      return;
    }

    if (_wasPlaying != widget.state.playing) {
      _wasPlaying = widget.state.playing;
      if (widget.state.playing) {
        await player.play();
      } else {
        await player.pause();
      }
    }
    if (!widget.state.playing) await player.seek(sourcePosition);
  }

  @override
  void dispose() {
    widget.state.removeListener(_syncPlayback);
    final player = _player;
    if (player != null) unawaited(player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clip = widget.clip;
    final media = widget.media;
    final base = clip?.color ?? Colors.black;
    final cropAspectRatio = clip?.cropAspectRatio;
    if (_controller != null &&
        media?.type == MediaType.video &&
        _playerError == null) {
      if (widget.hideVideoOutput) return placeholder(base);
      return _videoOutput(_controller!, clip);
    }
    if (media?.type == MediaType.image) {
      return _imageOutput(media!, clip, cropAspectRatio, base);
    }
    return _placeholderSurface(base, clip);
  }

  Widget buildFullscreenContent() {
    final clip = widget.clip;
    final media = widget.media;
    final base = clip?.color ?? Colors.black;
    if (_controller != null &&
        media?.type == MediaType.video &&
        _playerError == null) {
      return _videoOutput(_controller!, clip);
    }
    if (media?.type == MediaType.image) {
      return _imageOutput(media!, clip, clip?.cropAspectRatio, base);
    }
    return _placeholderSurface(base, clip);
  }

  Widget _videoOutput(VideoController controller, TimelineClip? clip) {
    final cropAspectRatio = clip?.cropAspectRatio;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Transform.flip(
        flipX: clip?.flippedHorizontally ?? false,
        child: Center(
          child: cropAspectRatio == null
              ? Video(
                  controller: controller,
                  controls: null,
                  fit: BoxFit.contain,
                )
              : AspectRatio(
                  aspectRatio: cropAspectRatio,
                  child: Video(
                    controller: controller,
                    controls: null,
                    fit: BoxFit.cover,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _imageOutput(
    MediaItem media,
    TimelineClip? clip,
    double? cropAspectRatio,
    Color base,
  ) {
    final image = Image.file(
      File(media.path),
      fit: cropAspectRatio == null ? BoxFit.contain : BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder(base),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Transform.flip(
        flipX: clip?.flippedHorizontally ?? false,
        child: Center(
          child: cropAspectRatio == null
              ? image
              : AspectRatio(aspectRatio: cropAspectRatio, child: image),
        ),
      ),
    );
  }

  Widget _placeholderSurface(Color base, TimelineClip? clip) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: Stack(
      fit: StackFit.expand,
      children: [
        placeholder(base),
        if (_playerError != null)
          Center(
            child: Text(
              'Preview error: $_playerError',
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        if (clip != null)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                clip.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ),
          ),
      ],
    ),
  );

  Widget placeholder(Color base) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(base, Colors.white, 0.15)!,
          Color.lerp(base, Colors.black, 0.7)!,
        ],
      ),
    ),
    child: Center(
      child: Text(
        widget.media?.type == MediaType.audio
            ? 'Audio clip'
            : widget.clip?.label ?? 'No clip at playhead',
        style: const TextStyle(color: Colors.white70, fontSize: 15),
      ),
    ),
  );
}
