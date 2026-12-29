// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show Size, WidgetsFlutterBinding;
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:evideo_edit/main.dart';

void main() {
  setUpAll(() async {
    WidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('Editor shows media controls and an empty project', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EVideoEditorApp());
    await tester.pumpAndSettle();

    expect(find.text('Project Media'), findsOneWidget);
    expect(find.text('Upload'), findsOneWidget);
    expect(find.text('No clip at playhead'), findsOneWidget);
  });

  testWidgets('Phone home screen shows video and photo creation actions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EVideoEditorApp());
    await tester.pumpAndSettle();

    expect(find.text('New project'), findsOneWidget);
    expect(find.text('Edit photo'), findsOneWidget);
    expect(find.text('AI tools'), findsOneWidget);
    expect(find.text('Audio'), findsOneWidget);
    expect(find.text('All tools'), findsOneWidget);
    expect(find.text('Projects'), findsOneWidget);

    await tester.tap(find.text('New project'));
    await tester.pumpAndSettle();

    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Project Media'), findsNothing);

    await tester.tap(find.text('All tools'));
    await tester.pumpAndSettle();

    expect(find.text('Available tools'), findsOneWidget);
    expect(find.text('Import media'), findsOneWidget);
    expect(find.text('Crop & flip'), findsOneWidget);
    expect(find.text('Trim & split'), findsOneWidget);
    expect(find.text('Audio controls'), findsOneWidget);
    expect(find.text('AI Studio'), findsOneWidget);
    expect(find.text('Export'), findsOneWidget);
    expect(find.text('Project Media'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mobile AI tools are grouped into scrollable categories', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EVideoEditorApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI tools'));
    await tester.pumpAndSettle();

    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Photo editing'), findsOneWidget);
    expect(find.text('Video upscaler'), findsOneWidget);
    expect(find.text('AI dubbing'), findsOneWidget);
    expect(find.text('Object removal'), findsOneWidget);
    expect(find.text('AI NEEDED'), findsWidgets);
    expect(find.text('New project'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mobile editor uses the preview, timeline, and bottom dock', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EVideoEditorApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue editing'));
    await tester.pumpAndSettle();

    expect(find.text('Export'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Audio'), findsOneWidget);
    expect(find.text('Captions'), findsOneWidget);
    expect(find.text('Project Media'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Elements').first);
    await tester.pumpAndSettle();

    expect(find.text('Search elements'), findsOneWidget);
    expect(find.text('Stock videos'), findsOneWidget);
    expect(find.text('Photos'), findsWidgets);
    expect(find.text('AI avatars'), findsOneWidget);
    expect(find.text('Stickers'), findsWidgets);
    expect(
      find.text(
        'Preview catalog. These sample assets are not available to add.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Effects').first);
    await tester.pumpAndSettle();

    expect(find.text('Video effects'), findsOneWidget);
    expect(find.text('Body effects'), findsOneWidget);
    expect(find.text('Search effects'), findsOneWidget);
    expect(find.text('Trending'), findsOneWidget);
    expect(find.text('Text Firework'), findsOneWidget);

    await tester.tap(find.text('Body effects'));
    await tester.pumpAndSettle();

    expect(find.text('Face Light'), findsOneWidget);
    expect(find.text('Text Firework'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Filters').first);
    await tester.pumpAndSettle();

    expect(find.text('Featured'), findsOneWidget);
    expect(find.text('Christmas'), findsOneWidget);
    expect(find.text('New Year'), findsOneWidget);
    expect(find.text('UNAVAILABLE'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Desktop sidebar opens Effects panel', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EVideoEditorApp());
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Effects'));
    await tester.pumpAndSettle();

    expect(find.text('Search effects'), findsOneWidget);
    expect(find.text('Trending'), findsOneWidget);

    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();

    expect(find.text('Featured'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AI Tools opens the local preview and labels model-only tools', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EVideoEditorApp());
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('AI Tools').first);
    await tester.pumpAndSettle();

    expect(find.text('AI Studio'), findsOneWidget);
    expect(find.text('Auto captions'), findsOneWidget);
    expect(find.text('Text to speech'), findsOneWidget);
    expect(find.text('AI NEEDED'), findsWidgets);

    await tester.tap(find.text('Auto captions'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('No provider is connected in this preview'),
      findsOneWidget,
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
  });
}
