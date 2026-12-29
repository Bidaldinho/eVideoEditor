import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import '../models/project_models.dart';

typedef _AbiVersionNative = Int32 Function();
typedef _AbiVersionDart = int Function();

typedef _ValidateTimelineNative =
    Int32 Function(
      Pointer<Int64>,
      Pointer<Int64>,
      Pointer<Int64>,
      Pointer<Int64>,
      IntPtr,
      Pointer<Int64>,
    );
typedef _ValidateTimelineDart =
    int Function(
      Pointer<Int64>,
      Pointer<Int64>,
      Pointer<Int64>,
      Pointer<Int64>,
      int,
      Pointer<Int64>,
    );

class VideoCore {
  VideoCore._() {
    if (!isAvailable) {
      throw UnsupportedError(
        'The native video core is currently built for Android and Linux.',
      );
    }

    final libraryPath = Platform.isLinux
        ? '${File(Platform.resolvedExecutable).parent.path}'
              '${Platform.pathSeparator}lib${Platform.pathSeparator}'
              'libevideo_core.so'
        : 'libevideo_core.so';
    final library = DynamicLibrary.open(libraryPath);
    final abiVersion = library
        .lookupFunction<_AbiVersionNative, _AbiVersionDart>(
          'evideo_core_abi_version',
        )();
    if (abiVersion != 1) {
      throw StateError(
        'Unsupported native video core ABI version: $abiVersion',
      );
    }
    _validateTimeline = library
        .lookupFunction<_ValidateTimelineNative, _ValidateTimelineDart>(
          'evideo_core_validate_timeline',
        );
  }

  static final VideoCore instance = VideoCore._();

  static bool get isAvailable => Platform.isAndroid || Platform.isLinux;

  static VideoCore? tryGet() {
    if (!isAvailable) return null;
    try { return instance; } catch (_) { return null; }
  }
  
  late final _ValidateTimelineDart _validateTimeline;

  int validateTimeline(List<TimelineClip> clips, Map<String, MediaItem> media) {
    final timelineStarts = calloc<Int64>(clips.length);
    final sourceStarts = calloc<Int64>(clips.length);
    final clipDurations = calloc<Int64>(clips.length);
    final sourceDurations = calloc<Int64>(clips.length);
    final resultDuration = calloc<Int64>();

    try {
      for (var index = 0; index < clips.length; index++) {
        final clip = clips[index];
        final item = media[clip.mediaId];
        if (item == null) {
          throw StateError(
            'Timeline clip "${clip.label}" has no media source.',
          );
        }
        timelineStarts[index] = clip.start.inMilliseconds;
        sourceStarts[index] = clip.sourceStart.inMilliseconds;
        clipDurations[index] = clip.duration.inMilliseconds;
        sourceDurations[index] = item.duration.inMilliseconds;
      }

      final status = _validateTimeline(
        timelineStarts,
        sourceStarts,
        clipDurations,
        sourceDurations,
        clips.length,
        resultDuration,
      );
      if (status != 0) {
        throw StateError(
          'The native core rejected the timeline (validation code $status).',
        );
      }
      return resultDuration.value;
    } finally {
      calloc
        ..free(timelineStarts)
        ..free(sourceStarts)
        ..free(clipDurations)
        ..free(sourceDurations)
        ..free(resultDuration);
    }
  }
}
