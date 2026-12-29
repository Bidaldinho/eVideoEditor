import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_full/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_full/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_full/return_code.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';

import '../models/project_models.dart';
import '../state/editor_state.dart';
import 'video_core.dart';

class MediaProcessingService {
  int _nextMediaId = 0;

  Future<MediaItem> importFile(Stream<List<int>> contents, String name) async {
    final type = mediaType(name);
    final directory = await mediaDirectory();
    final extension = _extension(name);
    final id =
        'media_${DateTime.now().microsecondsSinceEpoch}_${_nextMediaId++}';
    final localPath =
        '${directory.path}${Platform.pathSeparator}$id${extension.isEmpty ? '' : '.$extension'}';
    final localFile = File(localPath);
    var fileStaged = false;

    try {
      final sink = localFile.openWrite();
      try {
        await sink.addStream(contents);
      } finally {
        await sink.close();
      }
      if (await localFile.length() == 0) {
        throw StateError('The selected file is empty.');
      }
      fileStaged = true;

      final session = await FFprobeKit.getMediaInformation(localPath);
      final information = session.getMediaInformation();
      if (information == null) {
        final logs = await session.getAllLogsAsString();
        final details = logs?.trim();
        throw StateError(
          details == null || details.isEmpty
              ? 'FFprobe could not read "$name".'
              : 'FFprobe could not read "$name": $details',
        );
      }
      final streamProperties = information.getProperty('streams');
      final durationSeconds =
          double.tryParse(information.getDuration() ?? '') ?? 0;
      final duration = type == MediaType.image
          ? const Duration(seconds: 5)
          : Duration(milliseconds: (durationSeconds * 1000).round());
      if (type != MediaType.image && duration <= Duration.zero) {
        throw StateError('Could not read the duration of "$name".');
      }
      final hasAudio =
          streamProperties is Iterable &&
          streamProperties.any(
            (stream) => stream is Map && stream['codec_type'] == 'audio',
          );
      return MediaItem(
        id: id,
        name: name,
        type: type,
        duration: duration,
        color: _colorFor(name),
        path: localPath,
        hasAudio: hasAudio,
      );
    } catch (error, stackTrace) {
      if (await localFile.exists()) await localFile.delete();
      final operation = fileStaged ? 'inspect' : 'stage';
      final details = error.toString();
      Error.throwWithStackTrace(
        StateError(
          'Could not $operation "$name": '
          '${details.startsWith('Bad state: ') ? details.substring(11) : details}',
        ),
        stackTrace,
      );
    }
  }

  Future<String> exportTimeline(EditorState state) async {
    final itemsById = {for (final item in state.media) item.id: item};
    final videoClips = [
      for (final track in state.tracks)
        if (track.kind == TrackKind.video && track.enabled) ...track.clips,
    ]..sort((a, b) => a.start.compareTo(b.start));
    final audioClips = [
      for (final track in state.tracks)
        if (track.kind == TrackKind.audio && track.enabled) ...track.clips,
    ];

    final usableVideo = videoClips.where((clip) {
      final item = itemsById[clip.mediaId];
      return item != null &&
          (item.type == MediaType.video || item.type == MediaType.image);
    }).toList();
    final usableAudio = <({TimelineClip clip, MediaItem item})>[];
    for (final clip in audioClips) {
      final item = itemsById[clip.mediaId];
      if (item != null && item.type == MediaType.audio) {
        usableAudio.add((clip: clip, item: item));
      }
    }
    for (final clip in usableVideo) {
      final item = itemsById[clip.mediaId]!;
      if (item.hasAudio) usableAudio.add((clip: clip, item: item));
    }

    if (usableVideo.isEmpty && usableAudio.isEmpty) {
      throw StateError(
        'Add a video, image, or audio clip to the timeline first.',
      );
    }

    final timelineClips = [
      ...usableVideo,
      for (final entry in usableAudio)
        if (entry.item.type == MediaType.audio) entry.clip,
    ];
    final core = VideoCore.tryGet();
    final exportDuration = core != null
        ? Duration(
            milliseconds: core.validateTimeline(timelineClips, itemsById),
          )
        : timelineClips.fold<Duration>(
            Duration.zero,
            (end, clip) => clip.end > end ? clip.end : end,
          );

    final outputDirectory = await exportDirectory();
    final hasVideo = usableVideo.isNotEmpty;
    final outputPath = await uniqueOutputPath(
      outputDirectory,
      safeName(state.projectName),
      hasVideo ? 'mp4' : 'm4a',
    );
    final arguments = <String>[];
    final filters = <String>[];
    final audioLabels = <String>[];
    final totalSeconds = _seconds(exportDuration);
    var inputIndex = 0;

    if (hasVideo) {
      final (width, height) = _outputDimensions(state);
      arguments.addAll([
        '-f',
        'lavfi',
        '-i',
        'color=c=black:s=${width}x$height:r=30:d=$totalSeconds',
      ]);
      inputIndex = 1;
      var overlayBase = '0:v';
      for (var index = 0; index < usableVideo.length; index++) {
        final clip = usableVideo[index];
        final item = itemsById[clip.mediaId]!;
        arguments.addAll(inputArguments(item, clip));
        final label = 'video$index';
        final output = 'composite$index';
        final videoFilters = <String>[
          ..._clipVideoFilters(clip),
          'scale=$width:$height:force_original_aspect_ratio=decrease',
          'pad=$width:$height:(ow-iw)/2:(oh-ih)/2',
          'setsar=1',
          'format=yuv420p',
          'setpts=PTS-STARTPTS+${_seconds(clip.start)}/TB[$label]',
        ];
        filters.add('[$inputIndex:v:0]${videoFilters.join(',')}');
        filters.add(
          '[$overlayBase][$label]overlay=eof_action=pass:shortest=0:repeatlast=0[$output]',
        );
        overlayBase = output;
        inputIndex++;
      }
      filters.add('[$overlayBase]null[vout]');
    }

    for (var index = 0; index < usableAudio.length; index++) {
      final entry = usableAudio[index];
      final clip = entry.clip;
      final item = entry.item;
      final matchingVideoIndex = usableVideo.indexOf(clip);
      final audioInputIndex = matchingVideoIndex >= 0
          ? matchingVideoIndex + 1
          : inputIndex++;
      if (matchingVideoIndex < 0) {
        arguments.addAll(inputArguments(item, clip));
      }
      final label = 'audio$index';
      final delay = clip.start.inMilliseconds;
      filters.add(
        '[$audioInputIndex:a:0]'
        '${_audioFilters(clip, delay, state.volume).join(',')}[$label]',
      );
      audioLabels.add(label);
    }

    if (audioLabels.length == 1) {
      filters.add('[${audioLabels.single}]anull[aout]');
    } else if (audioLabels.length > 1) {
      filters.add(
        '${audioLabels.map((label) => '[$label]').join()}'
        'amix=inputs=${audioLabels.length}:duration=longest:dropout_transition=0[aout]',
      );
    }

    arguments.addAll(['-filter_complex', filters.join(';')]);
    if (hasVideo) arguments.addAll(['-map', '[vout]']);
    if (audioLabels.isNotEmpty) {
      arguments.addAll(['-map', '[aout]']);
    } else if (hasVideo) {
      arguments.add('-an');
    }
    arguments.addAll([
      if (hasVideo) ...['-c:v', 'mpeg4', '-q:v', '3', '-pix_fmt', 'yuv420p'],
      if (audioLabels.isNotEmpty) ...['-c:a', 'aac', '-b:a', '192k'],
      '-t',
      totalSeconds,
      '-movflags',
      '+faststart',
      outputPath,
    ]);

    await runFfmpeg(arguments);
    final output = File(outputPath);
    if (!await output.exists() || await output.length() == 0) {
      throw StateError('FFmpeg completed but did not create an output file.');
    }
    return outputPath;
  }

  Future<String> exportSnapshot(EditorState state) async {
    final clip = state.currentVideoClip;
    if (clip == null) {
      throw StateError(
        'Move the playhead over a video clip to take a snapshot.',
      );
    }
    final item = state.media
        .where((item) => item.id == clip.mediaId)
        .firstOrNull;
    if (item == null ||
        (item.type != MediaType.video && item.type != MediaType.image)) {
      throw StateError('The selected clip has no visual source.');
    }
    final sourcePosition = clip.sourceStart + (state.playhead - clip.start);
    final directory = await exportDirectory();
    final outputPath = await uniqueOutputPath(
      directory,
      '${safeName(state.projectName)}_snapshot',
      'jpg',
    );
    await runFfmpeg([
      if (item.type == MediaType.video) ...['-ss', _seconds(sourcePosition)],
      '-i',
      item.path,
      if (_clipVideoFilters(clip).isNotEmpty) ...[
        '-vf',
        _clipVideoFilters(clip).join(','),
      ],
      '-frames:v',
      '1',
      '-q:v',
      '2',
      '-update',
      '1',
      outputPath,
    ]);
    return outputPath;
  }

  Future<String?> saveExportAs(String path) async {
    final name = path.split(Platform.pathSeparator).last;
    final extension = _extension(name);
    final mimeType = switch (extension) {
      'mp4' => 'video/mp4',
      'm4a' => 'audio/mp4',
      'jpg' => 'image/jpeg',
      _ => 'application/octet-stream',
    };
    return FileSaver.instance.saveAs(
      name: name.substring(0, name.length - extension.length - 1),
      filePath: path,
      fileExtension: extension,
      mimeType: MimeType.custom,
      customMimeType: mimeType,
    );
  }

  Future<Directory> mediaDirectory() async {
    final directory = Directory(
      '${await projectDirectoryPath()}${Platform.pathSeparator}media',
    );
    await directory.create(recursive: true);
    return directory;
  }

  Future<Directory> exportDirectory() async {
    final directory = Directory(await projectDirectoryPath());
    await directory.create(recursive: true);
    return directory;
  }

  Future<String> projectDirectoryPath() async {
    final documents = await getApplicationDocumentsDirectory();
    return '${documents.path}${Platform.pathSeparator}eVideo_editor';
  }

  Future<String?> saveToGallery(String path) async {
    if (!(Platform.isAndroid || Platform.isIOS)) return null;
    final ext = _extension(path);
    final isVideo = ext == 'mp4';
    final isImage = ext == 'jpg';
    if (!isVideo && !isImage) return null;

    if (!await Gal.hasPermission(toAlbum: true)) {
      await Gal.requestPermission(toAlbum: true);
      if (!await Gal.hasPermission(toAlbum: true)) {
        throw StateError('Gallery permission was denied.');
      }
    }
    if (isVideo) {
      await Gal.putVideo(path, album: 'eVideo_editor');
    } else {
      await Gal.putImage(path, album: 'eVideo_editor');
    }
    return 'Gallery > eVideo_editor';
  }

  List<String> inputArguments(MediaItem item, TimelineClip clip) => [
    if (item.type == MediaType.image) ...[
      '-loop',
      '1',
      '-t',
      _seconds(clip.duration),
    ] else ...[
      '-ss',
      _seconds(clip.sourceStart),
      '-t',
      _seconds(clip.duration),
    ],
    '-i',
    item.path,
  ];

  Future<void> runFfmpeg(List<String> arguments) async {
    final session = await FFmpegKit.executeWithArguments(arguments);
    final returnCode = await session.getReturnCode();
    if (!ReturnCode.isSuccess(returnCode)) {
      final logs = await session.getAllLogsAsString();
      throw StateError(
        'FFmpeg export failed:\n${logs ?? 'No FFmpeg log was returned.'}',
      );
    }
  }

  Future<String> uniqueOutputPath(
    Directory directory,
    String baseName,
    String extension,
  ) async {
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File(
      '${directory.path}${Platform.pathSeparator}${baseName}_$timestamp.$extension',
    );
    return file.path;
  }

  (int, int) _outputDimensions(EditorState state) {
    final longestSide = switch (state.resolution) {
      '720p' => 1280,
      '1440p' => 2560,
      '4K' => 3840,
      _ => 1920,
    };
    final ratio = state.aspect;
    int even(double value) => (value.round() ~/ 2) * 2;
    return ratio >= 1
        ? (longestSide, even(longestSide / ratio))
        : (even(longestSide * ratio), longestSide);
  }

  String _seconds(Duration duration) =>
      (duration.inMilliseconds / 1000).toStringAsFixed(3);

  List<String> _audioFilters(
    TimelineClip clip,
    int delayMilliseconds,
    double masterVolume,
  ) {
    final durationMs = clip.duration.inMilliseconds;
    final fadeIn = Duration(
      milliseconds: clip.audioFadeIn.inMilliseconds
          .clamp(0, durationMs)
          .toInt(),
    );
    final fadeOut = Duration(
      milliseconds: clip.audioFadeOut.inMilliseconds
          .clamp(0, durationMs)
          .toInt(),
    );
    return [
      'atrim=duration=${_seconds(clip.duration)}',
      'asetpts=PTS-STARTPTS',
      'volume=${masterVolume.toStringAsFixed(3)}',
      'volume=${clip.audioGainDb.toStringAsFixed(1)}dB',
      if (fadeIn > Duration.zero) 'afade=t=in:st=0:d=${_seconds(fadeIn)}',
      if (fadeOut > Duration.zero)
        'afade=t=out:st=${_seconds(clip.duration - fadeOut)}:'
            'd=${_seconds(fadeOut)}',
      if (clip.noiseReduction) 'afftdn',
      'adelay=$delayMilliseconds:all=1',
    ];
  }

  List<String> _clipVideoFilters(TimelineClip clip) => [
    if (clip.cropAspectRatio case final ratio?) _cropFilter(ratio),
    if (clip.flippedHorizontally) 'hflip',
  ];

  String _cropFilter(double aspectRatio) {
    final ratio = aspectRatio.toStringAsFixed(6);
    return "crop=w='if(gt(iw/ih,$ratio),ih*$ratio,iw)':"
        "h='if(gt(iw/ih,$ratio),ih,iw/$ratio)':"
        "x='(iw-ow)/2':y='(ih-oh)/2'";
  }

  String safeName(String value) =>
      value.replaceAll(RegExp(r'[^\w.-]+'), '_').replaceAll(RegExp(r'_+'), '_');

  String _extension(String name) {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  MediaType mediaType(String name) {
    final extension = _extension(name);
    if (const {
      'mp3',
      'wav',
      'aac',
      'm4a',
      'flac',
      'ogg',
      'opus',
      'wma',
    }.contains(extension)) {
      return MediaType.audio;
    }
    if (const {
      'jpg',
      'jpeg',
      'png',
      'webp',
      'bmp',
      'gif',
      'heic',
    }.contains(extension)) {
      return MediaType.image;
    }
    if (const {
      'mp4',
      'mov',
      'mkv',
      'avi',
      'webm',
      'm4v',
      '3gp',
      'mpeg',
      'mpg',
    }.contains(extension)) {
      return MediaType.video;
    }
    throw UnsupportedError('The file type of "$name" is not supported.');
  }

  Color _colorFor(String name) {
    final red = 70 + (name.hashCode & 0x7F);
    final green = 50 + ((name.hashCode >> 8) & 0x7F);
    final blue = 70 + ((name.hashCode >> 16) & 0x7F);
    return Color(0xFF000000 | (red << 16) | (green << 8) | blue);
  }
}
