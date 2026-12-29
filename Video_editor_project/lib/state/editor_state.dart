import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/project_models.dart';

/// Single source of truth for the editor UI.
///
/// Holds the editable project state; media I/O is handled by services.
class EditorState extends ChangeNotifier {
  EditorState() {
    tracks = [
      Track(id: 'v1', name: 'Video 1', kind: TrackKind.video),
      Track(id: 'a1', name: 'Audio 1', kind: TrackKind.audio),
    ];
  }

  // project
  String projectName = 'Cinematic Journey';
  final List<MediaItem> media = [];
  List<Track> tracks = [];
  VoidCallback? onProjectChanged;
  double volume = 1;

  // playback
  Duration playhead = Duration.zero;
  bool playing = false;
  Timer? _ticker;

  // view
  double pxPerSecond = 14.7;
  static const double minZoom = 0.01;
  static const double maxZoom = 60;
  String? selectedClipId;
  SidebarTab sidebarTab = SidebarTab.media;
  MediaFilter filter = MediaFilter.all;
  String query = '';
  bool sortByDuration = false;
  String resolution = '1080p';
  String aspectLabel = '16:9';
  DateTime lastSaved = DateTime.now();

  // undo / redo
  final List<List<Track>> _undo = [];
  final List<List<Track>> _redo = [];
  int _nextId = 100;

  static const aspects = {
    '16:9': 16 / 9,
    '9:16': 9 / 16,
    '1:1': 1.0,
    '4:5': 4 / 5,
  };
  static const resolutions = ['720p', '1080p', '1440p', '4K'];

  double get aspect => aspects[aspectLabel] ?? 16 / 9;

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  Duration get total {
    var end = Duration.zero;
    for (final t in tracks) {
      for (final c in t.clips) {
        if (c.end > end) end = c.end;
      }
    }
    return end;
  }

  List<MediaItem> get filteredMedia {
    final q = query.trim().toLowerCase();
    final filtered = media.where((m) {
      final okType = switch (filter) {
        MediaFilter.all => true,
        MediaFilter.video => m.type == MediaType.video,
        MediaFilter.audio => m.type == MediaType.audio,
        MediaFilter.images => m.type == MediaType.image,
      };
      return okType && (q.isEmpty || m.name.toLowerCase().contains(q));
    }).toList();
    if (sortByDuration) {
      filtered.sort((a, b) => a.duration.compareTo(b.duration));
    } else {
      filtered.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    }
    return filtered;
  }

  TimelineClip? get currentVideoClip {
    for (final t in tracks.where((t) => t.kind == TrackKind.video)) {
      for (final c in t.clips) {
        if (playhead >= c.start && playhead < c.end) return c;
      }
    }
    return null;
  }

  TimelineClip? get selectedClip {
    for (final t in tracks) {
      for (final c in t.clips) {
        if (c.id == selectedClipId) return c;
      }
    }
    return null;
  }

  bool get canFlipSelectedHorizontally {
    return canCropSelectedClip;
  }

  bool get canCropSelectedClip {
    final item = _mediaForClip(selectedClip);
    return item != null &&
        (item.type == MediaType.video || item.type == MediaType.image);
  }

  bool get canAdjustSelectedClipAudio {
    final item = _mediaForClip(selectedClip);
    return item != null &&
        (item.type == MediaType.audio ||
            (item.type == MediaType.video && item.hasAudio));
  }

  // playback

  void managePlay() {
    if (playing) {
      _stop();
    } else {
      if (playhead >= total) playhead = Duration.zero;
      playing = true;
      _ticker = Timer.periodic(const Duration(milliseconds: 33), (_) {
        playhead += const Duration(milliseconds: 33);
        if (playhead >= total) {
          playhead = total;
          _stop();
        }
        notifyListeners();
      });
      notifyListeners();
    }
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
    playing = false;
    notifyListeners();
  }

  void seek(Duration d) {
    final max = total;
    playhead = d < Duration.zero ? Duration.zero : (d > max ? max : d);
    notifyListeners();
  }

  void seekSeconds(double s) =>
      seek(Duration(milliseconds: (s * 1000).round()));

  void jumpToStart() => seek(Duration.zero);

  void jumpToEnd() => seek(total);

  void jumpToNextCut() {
    final cuts = <Duration>{Duration.zero, total};
    for (final t in tracks) {
      for (final c in t.clips) {
        cuts
          ..add(c.start)
          ..add(c.end);
      }
    }
    final next = (cuts.where((d) => d > playhead).toList()..sort());
    seek(next.isEmpty ? total : next.first);
  }

  // view

  void setSidebar(SidebarTab t) {
    sidebarTab = t;
    notifyListeners();
  }

  void setFilter(MediaFilter f) {
    filter = f;
    notifyListeners();
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  void setSortByDuration(bool value) {
    sortByDuration = value;
    notifyListeners();
  }

  void setZoom(double v) {
    pxPerSecond = v.clamp(minZoom, maxZoom);
    notifyListeners();
  }

  void fitTimeline(double availableWidth) {
    final durationSeconds = total.inMilliseconds / 1000;
    if (!availableWidth.isFinite ||
        availableWidth <= 0 ||
        durationSeconds <= 0) {
      return;
    }
    setZoom((availableWidth - 24) / durationSeconds);
  }

  void setResolution(String r) {
    resolution = r;
    changed();
  }

  void setAspect(String a) {
    aspectLabel = a;
    changed();
  }

  void setProjectName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == projectName) return;
    projectName = trimmed;
    changed();
  }

  void setVolume(double value) {
    volume = value.clamp(0, 1);
    changed();
  }

  void setSelectedClipAudioGainDb(double value) {
    final clip = selectedClip;
    if (clip == null || !canAdjustSelectedClipAudio || !value.isFinite) {
      return;
    }
    final clamped = value.clamp(-60, 6).toDouble();
    if (clip.audioGainDb == clamped) return;
    clip.audioGainDb = clamped;
    changed();
  }

  void setSelectedClipAudioFadeIn(Duration value) {
    _setSelectedClipFade(value, fadeIn: true);
  }

  void setSelectedClipAudioFadeOut(Duration value) {
    _setSelectedClipFade(value, fadeIn: false);
  }

  void setSelectedClipNoiseReduction(bool enabled) {
    final clip = selectedClip;
    if (clip == null ||
        !canAdjustSelectedClipAudio ||
        clip.noiseReduction == enabled) {
      return;
    }
    clip.noiseReduction = enabled;
    changed();
  }

  void select(String? id) {
    selectedClipId = id;
    notifyListeners();
  }

  void toggleTrack(String id) {
    final t = tracks.firstWhere((t) => t.id == id);
    t.enabled = !t.enabled;
    changed();
  }

  // editing

  void snapshot() {
    _undo.add(tracks.map((t) => t.copy()).toList());
    if (_undo.length > 100) _undo.removeAt(0);
    _redo.clear();
  }

  void changed() {
    notifyListeners();
    onProjectChanged?.call();
  }

  void undo() {
    if (_undo.isEmpty) return;
    _redo.add(tracks.map((t) => t.copy()).toList());
    tracks = _undo.removeLast();
    changed();
  }

  void redo() {
    if (_redo.isEmpty) return;
    _undo.add(tracks.map((t) => t.copy()).toList());
    tracks = _redo.removeLast();
    changed();
  }

  /// Call once when a drag starts so the whole drag is one undo step.
  void beginEdit() => snapshot();

  void moveClip(String id, double deltaSeconds) {
    final c = _findClip(id);
    if (c == null) return;
    final ms = c.start.inMilliseconds + (deltaSeconds * 1000).round();
    c.start = Duration(milliseconds: math.max(0, ms));
    changed();
  }

  void splitAtPlayhead() {
    final targets = <TimelineClip>[];
    if (selectedClip != null) {
      targets.add(selectedClip!);
    } else {
      for (final t in tracks) {
        targets.addAll(t.clips);
      }
    }
    final hit = targets
        .where((c) => playhead > c.start && playhead < c.end)
        .toList();
    if (hit.isEmpty) return;
    snapshot();
    for (final t in tracks) {
      for (final c in hit) {
        final i = t.clips.indexOf(c);
        if (i < 0) continue;
        final left = playhead - c.start;
        final right = c.duration - left;
        c.duration = left;
        t.clips.insert(
          i + 1,
          TimelineClip(
            id: 'c${_nextId++}',
            label: c.label,
            start: playhead,
            duration: right,
            color: c.color,
            mediaId: c.mediaId,
            sourceStart: c.sourceStart + left,
            flippedHorizontally: c.flippedHorizontally,
            cropAspectRatio: c.cropAspectRatio,
            audioGainDb: c.audioGainDb,
            audioFadeIn: c.audioFadeIn,
            audioFadeOut: c.audioFadeOut,
            noiseReduction: c.noiseReduction,
          ),
        );
      }
    }
    changed();
  }

  void deleteSelected() {
    final id = selectedClipId;
    if (id == null) return;
    snapshot();
    for (final t in tracks) {
      t.clips.removeWhere((c) => c.id == id);
    }
    selectedClipId = null;
    changed();
  }

  void trimSelectedRange(Duration sourceStart, Duration duration) {
    final clip = selectedClip;
    final item = _mediaForClip(clip);
    if (clip == null ||
        item == null ||
        sourceStart < Duration.zero ||
        duration <= Duration.zero ||
        sourceStart + duration > item.duration ||
        (sourceStart == clip.sourceStart && duration == clip.duration)) {
      return;
    }
    snapshot();
    clip
      ..sourceStart = sourceStart
      ..duration = duration;
    changed();
  }

  void setSelectedClipCropAspectRatio(double? aspectRatio) {
    final clip = selectedClip;
    if (clip == null ||
        !canCropSelectedClip ||
        (aspectRatio != null && (!aspectRatio.isFinite || aspectRatio <= 0)) ||
        clip.cropAspectRatio == aspectRatio) {
      return;
    }
    snapshot();
    clip.cropAspectRatio = aspectRatio;
    changed();
  }

  void flipSelectedHorizontally() {
    final clip = selectedClip;
    if (clip == null || !canFlipSelectedHorizontally) return;
    snapshot();
    clip.flippedHorizontally = !clip.flippedHorizontally;
    changed();
  }

  void addImportedMedia(MediaItem item) {
    media.add(item);
    addMediaToTimeline(item);
  }

  /// Appends a library item to the end of the matching track.
  void addMediaToTimeline(MediaItem m) {
    final track = tracks.firstWhere(
      (t) => m.type == MediaType.audio
          ? t.kind == TrackKind.audio
          : t.kind == TrackKind.video,
    );
    snapshot();
    var start = Duration.zero;
    for (final c in track.clips) {
      if (c.end > start) start = c.end;
    }
    track.clips.add(
      TimelineClip(
        id: 'c${_nextId++}',
        label: m.name,
        start: start,
        duration: m.duration,
        color: m.color,
        mediaId: m.id,
      ),
    );
    changed();
  }

  Map<String, Object?> toJson() => {
    'projectName': projectName,
    'resolution': resolution,
    'aspectLabel': aspectLabel,
    'volume': volume,
    'media': [
      for (final item in media)
        {
          'id': item.id,
          'name': item.name,
          'type': item.type.index,
          'duration': item.duration.inMilliseconds,
          'color': item.color.toARGB32(),
          'path': item.path,
          'hasAudio': item.hasAudio,
        },
    ],
    'tracks': [
      for (final track in tracks)
        {
          'id': track.id,
          'name': track.name,
          'kind': track.kind.index,
          'enabled': track.enabled,
          'clips': [
            for (final clip in track.clips)
              {
                'id': clip.id,
                'label': clip.label,
                'mediaId': clip.mediaId,
                'start': clip.start.inMilliseconds,
                'duration': clip.duration.inMilliseconds,
                'sourceStart': clip.sourceStart.inMilliseconds,
                'color': clip.color.toARGB32(),
                'flippedHorizontally': clip.flippedHorizontally,
                'cropAspectRatio': clip.cropAspectRatio,
                'audioGainDb': clip.audioGainDb,
                'audioFadeIn': clip.audioFadeIn.inMilliseconds,
                'audioFadeOut': clip.audioFadeOut.inMilliseconds,
                'noiseReduction': clip.noiseReduction,
              },
          ],
        },
    ],
  };

  void restoreFromJson(Map<String, Object?> data) {
    projectName = data['projectName'] as String? ?? projectName;
    resolution = data['resolution'] as String? ?? resolution;
    aspectLabel = data['aspectLabel'] as String? ?? aspectLabel;
    volume = (data['volume'] as num?)?.toDouble() ?? volume;

    media
      ..clear()
      ..addAll(
        (data['media'] as List<Object?>? ?? const []).map((value) {
          final item = value! as Map<String, Object?>;
          return MediaItem(
            id: item['id']! as String,
            name: item['name']! as String,
            type: MediaType.values[item['type']! as int],
            duration: Duration(milliseconds: item['duration']! as int),
            color: Color(item['color']! as int),
            path: item['path']! as String,
            hasAudio: item['hasAudio'] as bool? ?? false,
          );
        }),
      );

    final savedTracks = data['tracks'] as List<Object?>? ?? const [];
    if (savedTracks.isNotEmpty) {
      tracks = savedTracks.map((value) {
        final item = value! as Map<String, Object?>;
        final track = Track(
          id: item['id']! as String,
          name: item['name']! as String,
          kind: TrackKind.values[item['kind']! as int],
          clips: (item['clips'] as List<Object?>? ?? const []).map((value) {
            final clip = value! as Map<String, Object?>;
            return TimelineClip(
              id: clip['id']! as String,
              label: clip['label']! as String,
              mediaId: clip['mediaId'] as String?,
              start: Duration(milliseconds: clip['start']! as int),
              duration: Duration(milliseconds: clip['duration']! as int),
              sourceStart: Duration(milliseconds: clip['sourceStart']! as int),
              color: Color(clip['color']! as int),
              flippedHorizontally:
                  clip['flippedHorizontally'] as bool? ?? false,
              cropAspectRatio: (clip['cropAspectRatio'] as num?)?.toDouble(),
              audioGainDb: (clip['audioGainDb'] as num?)?.toDouble() ?? 0,
              audioFadeIn: Duration(
                milliseconds: clip['audioFadeIn'] as int? ?? 0,
              ),
              audioFadeOut: Duration(
                milliseconds: clip['audioFadeOut'] as int? ?? 0,
              ),
              noiseReduction: clip['noiseReduction'] as bool? ?? false,
            );
          }).toList(),
        );
        track.enabled = item['enabled'] as bool? ?? true;
        return track;
      }).toList();
    }
    notifyListeners();
  }

  void markSaved() {
    lastSaved = DateTime.now();
    notifyListeners();
  }

  TimelineClip? _findClip(String id) {
    for (final t in tracks) {
      for (final c in t.clips) {
        if (c.id == id) return c;
      }
    }
    return null;
  }

  void _setSelectedClipFade(Duration value, {required bool fadeIn}) {
    final clip = selectedClip;
    if (clip == null || !canAdjustSelectedClipAudio) return;
    final clamped = Duration(
      milliseconds: value.inMilliseconds
          .clamp(0, clip.duration.inMilliseconds)
          .toInt(),
    );
    final current = fadeIn ? clip.audioFadeIn : clip.audioFadeOut;
    if (current == clamped) return;
    if (fadeIn) {
      clip.audioFadeIn = clamped;
    } else {
      clip.audioFadeOut = clamped;
    }
    changed();
  }

  MediaItem? _mediaForClip(TimelineClip? clip) {
    if (clip == null) return null;
    return media.where((item) => item.id == clip.mediaId).firstOrNull;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
