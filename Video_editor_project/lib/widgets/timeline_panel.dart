import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/project_models.dart';
import '../state/editor_state.dart';
import '../theme/app_theme.dart';

const double _headerW = 132;
const double _rulerH = 34;
const _cropPresets = <String, double?>{
  'Original': null,
  '16:9': 16 / 9,
  '9:16': 9 / 16,
  '1:1': 1,
  '4:5': 4 / 5,
};

class TimelinePanel extends StatelessWidget {
  const TimelinePanel({
    super.key,
    required this.state,
    required this.onFeatureStatus,
  });

  final EditorState state;
  final ValueChanged<String> onFeatureStatus;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final pps = state.pxPerSecond;
        final contentSeconds = state.total.inMilliseconds / 1000 + 10;
        return Panel(
          child: Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) => _ToolBar(
                  state: state,
                  onFeatureStatus: onFeatureStatus,
                  onFitTimeline: () =>
                      state.fitTimeline(constraints.maxWidth - _headerW - 16),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final laneW = math.max(
                      contentSeconds * pps,
                      box.maxWidth - _headerW,
                    );
                    final playheadX =
                        state.playhead.inMilliseconds / 1000 * pps;
                    return SingleChildScrollView(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: _headerW,
                            child: Column(
                              children: [
                                const SizedBox(height: _rulerH),
                                for (final t in state.tracks)
                                  _TrackHeader(
                                    track: t,
                                    onToggle: () => state.toggleTrack(t.id),
                                  ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SizedBox(
                                width: laneW,
                                child: Stack(
                                  children: [
                                    Column(
                                      children: [
                                        _Ruler(state: state, width: laneW),
                                        for (final t in state.tracks)
                                          _Lane(state: state, track: t),
                                      ],
                                    ),
                                    Positioned(
                                      left: playheadX - 7,
                                      top: 0,
                                      bottom: 0,
                                      width: 14,
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.translucent,
                                        onHorizontalDragUpdate: (d) =>
                                            state.seekSeconds(
                                              state.playhead.inMilliseconds /
                                                      1000 +
                                                  d.delta.dx / pps,
                                            ),
                                        child: CustomPaint(
                                          painter: _PlayheadPainter(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- toolbar

class _ToolBar extends StatelessWidget {
  const _ToolBar({
    required this.state,
    required this.onFeatureStatus,
    required this.onFitTimeline,
  });

  final EditorState state;
  final ValueChanged<String> onFeatureStatus;
  final VoidCallback onFitTimeline;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: 720,
          child: Row(
            children: [
              _BuildButton(
                Icons.undo,
                'Undo (Ctrl+Z)',
                state.canUndo ? state.undo : null,
              ),
              _BuildButton(
                Icons.redo,
                'Redo (Ctrl+Shift+Z)',
                state.canRedo ? state.redo : null,
              ),
              const SizedBox(width: 14),
              _BuildButton(
                Icons.content_cut,
                'Trim selected clip',
                () => showTrimDialog(context, state),
              ),
              _BuildButton(
                Icons.call_split,
                'Split at playhead (S)',
                state.splitAtPlayhead,
              ),
              _BuildButton(
                Icons.delete_outline,
                'Delete (Del)',
                state.selectedClipId == null ? null : state.deleteSelected,
              ),
              _BuildButton(
                Icons.crop,
                'Crop selected clip',
                state.canCropSelectedClip
                    ? () => showCropDialog(context, state)
                    : null,
              ),
              _BuildButton(
                Icons.flip,
                'Flip Horizontal',
                state.canFlipSelectedHorizontally
                    ? state.flipSelectedHorizontally
                    : null,
              ),
              const SizedBox(width: 24),
              TextButton.icon(
                onPressed: () => onFeatureStatus('AI Tools'),
                icon: const Icon(
                  Icons.auto_awesome,
                  size: 16,
                  color: AppColors.accentSoft,
                ),
                label: const Text('AI Tools', style: TextStyle(fontSize: 13)),
              ),
              const Spacer(),
              _BuildButton(
                Icons.fit_screen,
                'Fit timeline to clips',
                onFitTimeline,
              ),
              _BuildButton(
                Icons.remove,
                'Zoom out',
                () => state.setZoom(state.pxPerSecond / 1.25),
              ),
              SizedBox(
                width: 120,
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
                    min: EditorState.minZoom,
                    max: EditorState.maxZoom,
                    value: state.pxPerSecond.clamp(
                      EditorState.minZoom,
                      EditorState.maxZoom,
                    ),
                    onChanged: state.setZoom,
                  ),
                ),
              ),
              _BuildButton(
                Icons.add,
                'Zoom in',
                () => state.setZoom(state.pxPerSecond * 1.25),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> showTrimDialog(BuildContext context, EditorState state) async {
    final clip = state.selectedClip;
    final item = clip == null
        ? null
        : state.media.where((item) => item.id == clip.mediaId).firstOrNull;
    if (clip == null || item == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a clip to trim it.')),
      );
      return;
    }
    final maxMs = math.max(item.duration.inMilliseconds, 1);
    var startMs = clip.sourceStart.inMilliseconds
        .clamp(0, maxMs - 1)
        .toDouble();
    var endMs = (clip.sourceStart.inMilliseconds + clip.duration.inMilliseconds)
        .clamp(startMs.round() + 1, maxMs)
        .toDouble();
    final trimRange = await showDialog<RangeValues>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Trim selected clip'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Choose the source in and out points.'),
              RangeSlider(
                min: 0,
                max: maxMs.toDouble(),
                values: RangeValues(startMs, endMs),
                labels: RangeLabels(
                  '${(startMs / 1000).toStringAsFixed(2)} s',
                  '${(endMs / 1000).toStringAsFixed(2)} s',
                ),
                onChanged: (range) => setDialogState(() {
                  startMs = range.start;
                  endMs = range.end;
                }),
              ),
              Text(
                'In: ${(startMs / 1000).toStringAsFixed(2)} s   '
                'Out: ${(endMs / 1000).toStringAsFixed(2)} s\n'
                'Duration: ${((endMs - startMs) / 1000).toStringAsFixed(2)} s',
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, RangeValues(startMs, endMs)),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (trimRange != null) {
      state.trimSelectedRange(
        Duration(milliseconds: trimRange.start.round()),
        Duration(milliseconds: (trimRange.end - trimRange.start).round()),
      );
    }
  }

  Future<void> showCropDialog(BuildContext context, EditorState state) async {
    final clip = state.selectedClip;
    if (clip == null || !state.canCropSelectedClip) return;
    final preset = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Crop selected clip'),
        children: [
          for (final entry in _cropPresets.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, entry.key),
              child: Row(
                children: [
                  Icon(
                    entry.value == clip.cropAspectRatio
                        ? Icons.check
                        : Icons.crop,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(entry.key),
                ],
              ),
            ),
        ],
      ),
    );
    if (preset != null) {
      state.setSelectedClipCropAspectRatio(_cropPresets[preset]);
    }
  }
}

class _BuildButton extends StatelessWidget {
  const _BuildButton(this.icon, this.tooltip, this.onTap);

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    iconSize: 20,
    visualDensity: VisualDensity.compact,
    color: AppColors.text,
    disabledColor: AppColors.border,
    onPressed: onTap,
    icon: Icon(icon),
  );
}

// ---------------------------------------------------------------- headers

class _TrackHeader extends StatelessWidget {
  const _TrackHeader({required this.track, required this.onToggle});

  final Track track;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isAudio = track.kind == TrackKind.audio;
    final on = track.enabled;
    return SizedBox(
      height: track.height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            InkWell(
              onTap: onToggle,
              child: Icon(
                isAudio
                    ? (on
                          ? Icons.volume_up_outlined
                          : Icons.volume_off_outlined)
                    : (on
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                size: 18,
                color: on ? AppColors.text : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                track.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: on ? AppColors.text : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- ruler

class _Ruler extends StatelessWidget {
  const _Ruler({required this.state, required this.width});

  final EditorState state;
  final double width;

  @override
  Widget build(BuildContext context) {
    final pps = state.pxPerSecond;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (d) => state.seekSeconds(d.localPosition.dx / pps),
      onHorizontalDragUpdate: (d) =>
          state.seekSeconds(d.localPosition.dx / pps),
      child: SizedBox(
        height: _rulerH,
        width: width,
        child: CustomPaint(painter: RulerPainter(pps)),
      ),
    );
  }
}

class RulerPainter extends CustomPainter {
  RulerPainter(this.pps);

  final double pps;

  @override
  void paint(Canvas canvas, Size size) {
    const steps = [
      1,
      2,
      5,
      10,
      20,
      30,
      60,
      120,
      300,
      600,
      1200,
      1800,
      3600,
      7200,
      14400,
      28800,
      43200,
      86400,
    ];
    final step = steps.firstWhere(
      (s) => s * pps >= 100,
      orElse: () => steps.last,
    );
    final tick = Paint()..color = AppColors.border;
    final major = Paint()..color = AppColors.textMuted;

    final minorStep = step / 5;
    for (var s = 0.0; s * pps < size.width; s += minorStep) {
      final x = s * pps;
      final isMajor = (s / step - (s / step).round()).abs() < 0.001;
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x, size.height - (isMajor ? 10 : 5)),
        isMajor ? major : tick,
      );
      if (isMajor) {
        final tp = TextPainter(
          text: TextSpan(
            text: hms(Duration(seconds: s.round())),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x + 4, 4));
      }
    }
  }

  @override
  bool shouldRepaint(RulerPainter old) => old.pps != pps;
}

// lanes & clips

class _Lane extends StatelessWidget {
  const _Lane({required this.state, required this.track});

  final EditorState state;
  final Track track;

  @override
  Widget build(BuildContext context) {
    final pps = state.pxPerSecond;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => state.select(null),
      child: Opacity(
        opacity: track.enabled ? 1 : 0.35,
        child: SizedBox(
          height: track.height,
          child: Stack(
            children: [
              for (final c in track.clips)
                Positioned(
                  left: c.start.inMilliseconds / 1000 * pps,
                  top: 4,
                  bottom: 4,
                  width: math.max(c.duration.inMilliseconds / 1000 * pps, 8),
                  child: GestureDetector(
                    onTap: () => state.select(c.id),
                    onHorizontalDragStart: (_) {
                      state.select(c.id);
                      state.beginEdit();
                    },
                    onHorizontalDragUpdate: (d) =>
                        state.moveClip(c.id, d.delta.dx / pps),
                    child: _ClipView(
                      clip: c,
                      kind: track.kind,
                      selected: state.selectedClipId == c.id,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClipView extends StatelessWidget {
  const _ClipView({
    required this.clip,
    required this.kind,
    required this.selected,
  });

  final TimelineClip clip;
  final TrackKind kind;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final border = Border.all(
      color: selected ? AppColors.accentSoft : Colors.transparent,
      width: 2,
    );
    switch (kind) {
      case TrackKind.text:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.accentDeep,
            borderRadius: BorderRadius.circular(6),
            border: border,
          ),
          child: Row(
            children: [
              const Icon(Icons.title, size: 14, color: AppColors.text),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  clip.label,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        );
      case TrackKind.video:
        return Container(
          padding: const EdgeInsets.all(6),
          alignment: Alignment.bottomLeft,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: border,
            gradient: LinearGradient(
              colors: [clip.color, Color.lerp(clip.color, Colors.black, 0.55)!],
            ),
          ),
          child: Text(
            clip.label,
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: const TextStyle(fontSize: 11, color: Colors.white),
          ),
        );
      case TrackKind.audio:
        return Container(
          decoration: BoxDecoration(
            color: Color.lerp(clip.color, Colors.black, 0.45),
            borderRadius: BorderRadius.circular(6),
            border: border,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: WavePainter(clip.label.hashCode, clip.color),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                child: Row(
                  children: [
                    const Icon(Icons.music_note, size: 13, color: Colors.white),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        clip.label,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }
}

/// Fake waveform. Replace with peaks produced by the C++/FFmpeg core.
class WavePainter extends CustomPainter {
  WavePainter(this.seed, this.color);

  final int seed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final p = Paint()
      ..color = Color.lerp(color, Colors.white, 0.25)!.withValues(alpha: 0.85)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final mid = size.height / 2 + 6;
    for (var x = 2.0; x < size.width; x += 4) {
      final h = (0.15 + rnd.nextDouble() * 0.85) * (size.height / 2 - 8);
      canvas.drawLine(Offset(x, mid - h), Offset(x, mid + h), p);
    }
  }

  @override
  bool shouldRepaint(WavePainter old) => old.seed != seed || old.color != color;
}

class _PlayheadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = AppColors.accentSoft;
    canvas.drawRect(Rect.fromLTWH(size.width / 2 - 1, 0, 2, size.height), p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, 14),
        const Radius.circular(3),
      ),
      p,
    );
  }

  @override
  bool shouldRepaint(_PlayheadPainter old) => false;
}
