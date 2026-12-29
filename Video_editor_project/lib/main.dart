import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import 'models/project_models.dart';
import 'screens/editor_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

import 'package:easy_localization/easy_localization.dart';
import 'services/translation_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(const EVideoEditorApp());
}

class EVideoEditorApp extends StatelessWidget {
  const EVideoEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    /*return MaterialApp(
      title: 'eVideo Editor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: Builder(
        builder: (context) {
          if (MediaQuery.sizeOf(context).shortestSide < 600) {
            return HomeScreen(
              onNewVideo: () => pickMediaAndOpenEditor(context, FileType.media),
              onEditPhoto: () =>
                  pickMediaAndOpenEditor(context, FileType.image),
              onOpenAiTools: () =>
                  openEditor(context, initialSidebarTab: SidebarTab.aiTools),
              onOpenAudio: () =>
                  openEditor(context, initialSidebarTab: SidebarTab.audio),
              onContinueEditing: () => openEditor(context),
            );
          }
          return const EditorScreen();
        },
      ),
    );*/
    return EasyLocalization(
      supportedLocales: supportedLocales,
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: true,
      useOnlyLangCode: true,
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'eVideo Editor',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: Builder(
            builder: (context) {
              if (MediaQuery.sizeOf(context).shortestSide < 600) {
                return HomeScreen(
                  onNewVideo: () =>
                      pickMediaAndOpenEditor(context, FileType.media),
                  onEditPhoto: () =>
                      pickMediaAndOpenEditor(context, FileType.image),
                  onOpenAiTools: () => openEditor(
                    context,
                    initialSidebarTab: SidebarTab.aiTools,
                  ),
                  onOpenAudio: () =>
                      openEditor(context, initialSidebarTab: SidebarTab.audio),
                  onContinueEditing: () => openEditor(context),
                );
              }
              return const EditorScreen();
            },
          ),
        ),
      ),
    );
  }
}

void openEditor(
  BuildContext context, {
  List<PlatformFile>? initialFiles,
  SidebarTab? initialSidebarTab,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => EditorScreen(
        initialFiles: initialFiles,
        initialSidebarTab: initialSidebarTab,
      ),
    ),
  );
}

Future<void> pickMediaAndOpenEditor(BuildContext context, FileType type) async {
  try {
    final files = await FilePicker.pickFiles(
      type: type,
      dialogTitle: type == FileType.image
          ? 'Choose photos'
          : 'Choose video, audio, or image files',
    );
    if (!context.mounted || files.isEmpty) return;
    openEditor(context, initialFiles: files);
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Could not open media picker: $error')),
      );
  }
}
