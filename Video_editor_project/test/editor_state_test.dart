import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:evideo_edit/models/project_models.dart';
import 'package:evideo_edit/state/editor_state.dart';

void main() {
  test('splitting a clip preserves source offsets and supports undo', () {
    final state = EditorState();
    state.addImportedMedia(
      const MediaItem(
        id: 'm1',
        name: 'clip.mp4',
        type: MediaType.video,
        duration: Duration(seconds: 12),
        color: Colors.blue,
        path: '/media/clip.mp4',
      ),
    );

    state.tracks.first.clips.single
      ..audioGainDb = -3
      ..audioFadeIn = const Duration(milliseconds: 500)
      ..noiseReduction = true;
    state.select(state.tracks.first.clips.single.id);
    state.setSelectedClipCropAspectRatio(1);
    state.flipSelectedHorizontally();
    state.seek(const Duration(seconds: 5));
    state.splitAtPlayhead();

    final clips = state.tracks.first.clips;
    expect(clips, hasLength(2));
    expect(clips.every((clip) => clip.flippedHorizontally), isTrue);
    expect(clips.every((clip) => clip.cropAspectRatio == 1), isTrue);
    expect(clips.every((clip) => clip.audioGainDb == -3), isTrue);
    expect(
      clips.every(
        (clip) => clip.audioFadeIn == const Duration(milliseconds: 500),
      ),
      isTrue,
    );
    expect(clips.every((clip) => clip.noiseReduction), isTrue);
    expect(clips[0].duration, const Duration(seconds: 5));
    expect(clips[1].sourceStart, const Duration(seconds: 5));
    expect(clips[1].duration, const Duration(seconds: 7));

    state.undo();
    expect(state.tracks.first.clips, hasLength(1));
    state.dispose();
  });

  test('project snapshot restores media and timeline settings', () {
    final source = EditorState();
    source.addImportedMedia(
      const MediaItem(
        id: 'm1',
        name: 'clip.mp4',
        type: MediaType.video,
        duration: Duration(seconds: 8),
        color: Colors.blue,
        path: '/media/clip.mp4',
      ),
    );
    final clip = source.tracks.first.clips.single;
    source.select(clip.id);
    source.flipSelectedHorizontally();
    source.setSelectedClipCropAspectRatio(1);
    clip
      ..audioGainDb = -6
      ..audioFadeIn = const Duration(milliseconds: 750)
      ..audioFadeOut = const Duration(seconds: 1)
      ..noiseReduction = true;
    source.setResolution('720p');
    final restored = EditorState()..restoreFromJson(source.toJson());

    expect(restored.media.single.path, '/media/clip.mp4');
    expect(restored.tracks.first.clips.single.flippedHorizontally, isTrue);
    expect(restored.tracks.first.clips.single.cropAspectRatio, 1);
    expect(restored.tracks.first.clips.single.audioGainDb, -6);
    expect(
      restored.tracks.first.clips.single.audioFadeIn,
      const Duration(milliseconds: 750),
    );
    expect(
      restored.tracks.first.clips.single.audioFadeOut,
      const Duration(seconds: 1),
    );
    expect(restored.tracks.first.clips.single.noiseReduction, isTrue);
    expect(
      restored.tracks.first.clips.single.duration,
      const Duration(seconds: 8),
    );
    expect(restored.resolution, '720p');

    source.dispose();
    restored.dispose();
  });

  test('horizontal flip supports undo and redo for selected visual clips', () {
    final state = EditorState();
    state.addImportedMedia(
      const MediaItem(
        id: 'm1',
        name: 'clip.mp4',
        type: MediaType.video,
        duration: Duration(seconds: 8),
        color: Colors.blue,
        path: '/media/clip.mp4',
      ),
    );
    final clip = state.tracks.first.clips.single;
    state.select(clip.id);

    expect(state.canFlipSelectedHorizontally, isTrue);
    state.flipSelectedHorizontally();
    expect(clip.flippedHorizontally, isTrue);

    state.undo();
    expect(state.selectedClip?.flippedHorizontally, isFalse);
    state.redo();
    expect(state.selectedClip?.flippedHorizontally, isTrue);
    state.dispose();
  });

  test('trimming updates source in/out points and crop supports undo', () {
    final state = EditorState();
    state.addImportedMedia(
      const MediaItem(
        id: 'm1',
        name: 'clip.mp4',
        type: MediaType.video,
        duration: Duration(seconds: 12),
        color: Colors.blue,
        path: '/media/clip.mp4',
      ),
    );
    final clip = state.tracks.first.clips.single;
    state.select(clip.id);

    state.trimSelectedRange(
      const Duration(seconds: 2),
      const Duration(seconds: 6),
    );
    expect(state.selectedClip?.sourceStart, const Duration(seconds: 2));
    expect(state.selectedClip?.duration, const Duration(seconds: 6));

    state.setSelectedClipCropAspectRatio(1);
    expect(state.selectedClip?.cropAspectRatio, 1);
    state.undo();
    expect(state.selectedClip?.cropAspectRatio, isNull);
    state.undo();
    expect(state.selectedClip?.sourceStart, Duration.zero);
    expect(state.selectedClip?.duration, const Duration(seconds: 12));
    state.dispose();
  });

  test(
    'audio inspector settings are undoable and restricted to audio clips',
    () {
      final state = EditorState();
      final audio = MediaItem(
        id: 'a1',
        name: 'music.mp3',
        type: MediaType.audio,
        duration: const Duration(seconds: 8),
        color: Colors.blue,
        path: '/media/music.mp3',
      );
      state.addImportedMedia(audio);
      final clip = state.tracks.last.clips.single;
      state.select(clip.id);

      expect(state.canAdjustSelectedClipAudio, isTrue);
      state.beginEdit();
      state.setSelectedClipAudioGainDb(-9);
      state.setSelectedClipAudioFadeIn(const Duration(seconds: 2));
      state.setSelectedClipNoiseReduction(true);
      expect(clip.audioGainDb, -9);
      expect(clip.audioFadeIn, const Duration(seconds: 2));
      expect(clip.noiseReduction, isTrue);

      state.undo();
      expect(state.selectedClip?.audioGainDb, 0);
      expect(state.selectedClip?.audioFadeIn, Duration.zero);
      expect(state.selectedClip?.noiseReduction, isFalse);

      state.select(null);
      expect(state.canAdjustSelectedClipAudio, isFalse);
      state.dispose();
    },
  );

  test(
    'fit timeline scales project duration into the available lane width',
    () {
      final state = EditorState();
      state.addImportedMedia(
        const MediaItem(
          id: 'm1',
          name: 'long-video.mp4',
          type: MediaType.video,
          duration: Duration(seconds: 120),
          color: Colors.blue,
          path: '/media/long-video.mp4',
        ),
      );

      state.fitTimeline(976);

      expect(state.pxPerSecond, closeTo((976 - 24) / 120, 0.001));
      expect(state.pxPerSecond * 120, lessThanOrEqualTo(976));
      state.dispose();
    },
  );
}
