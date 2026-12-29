# EVideoEditor

Flutter video/audio editor prototype with FFmpeg-based export and SQLite project
autosaving.

## Current workflow

On phones, the home screen offers **New project** to choose video, photo, or
audio media, plus shortcuts to **Edit photo**, **AI tools**, the audio library,
and the full editor. The Projects section opens the latest saved project.

1. Select **Upload** to choose video, audio, or image files from the device.
   Imported media is streamed into the app's `eVideo_editor/media` folder and
   added to the timeline, including Android files selected through a content URI.
2. Click a media card to add another copy to the timeline. Drag clips to position
   them, use **Trim selected clip**, split, undo/redo, and enable/disable tracks.
   Select an audio clip (or a video clip with audio) to adjust its gain, fade-in
   and fade-out, and noise reduction in the right inspector.
3. Select **Export** to render enabled video and audio tracks. Video exports use
   MP4 (MPEG-4 video/AAC audio); audio-only projects use M4A. A save dialog lets
   you also choose a user-accessible destination.

Exports are first written to the app documents folder under `eVideo_editor`.
Project metadata is stored in SQLite under the app support folder. These paths
are platform-specific; the save dialog can be used to copy an export to another
device location.

Video clips preview and play in the editor. The AI Studio preview includes local
FFmpeg noise reduction and aspect-ratio presets; speech transcription,
text-to-speech, background removal, smart editing, and script-to-video need an
AI model integration and are not available yet. No media is uploaded by these
preview tools. Transitions and text overlays are not implemented yet. The
initial C++ core is built with CMake for
Android and Linux and validates clip source ranges and calculates export
duration through a small C ABI called from Dart FFI; other platforms retain the
Dart duration calculation. FFmpeg still performs encoding; the native core does
not yet process or render media. The selected
FFmpeg package is LGPL-3.0;
review its license and distribution requirements before publishing the app.

On Linux, install the FFmpeg plugin build dependency before building:

```sh
sudo apt install libjson-glib-dev
```

## Development

```sh
flutter pub get
flutter analyze
flutter test
```
