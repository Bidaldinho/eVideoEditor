import 'package:flutter/material.dart';

enum MediaType { video, audio, image }

enum TrackKind { video, audio, text }

enum ClipKind { video, image, audio, text }

enum SidebarTab {
  media,
  aiTools,
  text,
  elements,
  effects,
  transitions,
  filters,
  audio,
  more,
}

enum MediaFilter { all, video, audio, images }

class MediaItem {
  const MediaItem({
    required this.id,
    required this.name,
    required this.type,
    required this.duration,
    required this.color,
    required this.path,
    this.hasAudio = false,
  });

  final String id;
  final String name;
  final MediaType type;
  final Duration duration;
  final Color color;
  final String path;
  final bool hasAudio;
}

class TimelineClip {
  TimelineClip({
    required this.id,
    required this.label,
    required this.start,
    required this.duration,
    required this.color,
    this.mediaId,
    this.sourceStart = Duration.zero,
    this.flippedHorizontally = false,
    this.cropAspectRatio,
    this.audioGainDb = 0,
    this.audioFadeIn = Duration.zero,
    this.audioFadeOut = Duration.zero,
    this.noiseReduction = false,
  });

  final String id;
  final String label;
  final String? mediaId;
  final Color color;
  Duration start;
  Duration duration;
  Duration sourceStart;
  bool flippedHorizontally;
  double? cropAspectRatio;
  double audioGainDb;
  Duration audioFadeIn;
  Duration audioFadeOut;
  bool noiseReduction;

  Duration get end => start + duration;

  TimelineClip copy() => TimelineClip(
    id: id,
    label: label,
    start: start,
    duration: duration,
    color: color,
    mediaId: mediaId,
    sourceStart: sourceStart,
    flippedHorizontally: flippedHorizontally,
    cropAspectRatio: cropAspectRatio,
    audioGainDb: audioGainDb,
    audioFadeIn: audioFadeIn,
    audioFadeOut: audioFadeOut,
    noiseReduction: noiseReduction,
  );
}

class Track {
  Track({
    required this.id,
    required this.name,
    required this.kind,
    List<TimelineClip>? clips,
  }) : clips = clips ?? [];

  final String id;
  final String name;
  final TrackKind kind;
  final List<TimelineClip> clips;
  bool enabled = true; // eye (video/text) or speaker (audio)

  double get height => switch (kind) {
    TrackKind.video => 84,
    TrackKind.audio => 60,
    TrackKind.text => 52,
  };

  Track copy() {
    final t = Track(
      id: id,
      name: name,
      kind: kind,
      clips: clips.map((c) => c.copy()).toList(),
    );
    t.enabled = enabled;
    return t;
  }
}

String _two(int v) => v.toString().padLeft(2, '0');

/// hh:mm:ss:ff at 30 fps, e.g. 00:00:12:15
String timecode(Duration d, {int fps = 30}) {
  final f = (d.inMilliseconds % 1000) * fps ~/ 1000;
  return '${_two(d.inHours)}:${_two(d.inMinutes % 60)}:${_two(d.inSeconds % 60)}:${_two(f)}';
}

/// hh:mm:ss, used by the ruler.
String hms(Duration d) =>
    '${_two(d.inHours)}:${_two(d.inMinutes % 60)}:${_two(d.inSeconds % 60)}';

/// mm:ss, used on media cards.
String mmss(Duration d) => '${_two(d.inMinutes)}:${_two(d.inSeconds % 60)}';
