import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/project_models.dart';
import '../services/media_processing_service.dart';
import '../services/project_storage.dart';
import '../state/editor_state.dart';
import '../theme/app_theme.dart';
import '../widgets/ai_tools_panel.dart';
import '../widgets/elements_panel.dart';
import '../widgets/effects_panel.dart';
import '../widgets/filters_panel.dart';
import '../widgets/media_panel.dart';
import '../widgets/inspector_panel.dart';
import '../widgets/preview_panel.dart';
import '../widgets/side_rail.dart';
import '../widgets/timeline_panel.dart';
import '../widgets/top_bar.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, this.initialFiles, this.initialSidebarTab});

  final List<PlatformFile>? initialFiles;
  final SidebarTab? initialSidebarTab;

  @override
  State<EditorScreen> createState() => EditorScreenState();
}

class EditorScreenState extends State<EditorScreen> {
  final EditorState state = EditorState();
  final MediaProcessingService _mediaService = MediaProcessingService();
  ProjectStorage? _projectStorage;
  Timer? _saveDebounce;
  String? _busyAction = 'Loading project...';

  @override
  void initState() {
    super.initState();
    final initialSidebarTab = widget.initialSidebarTab;
    if (initialSidebarTab != null) {
      state.setSidebar(initialSidebarTab);
      if (initialSidebarTab == SidebarTab.audio) {
        state.setFilter(MediaFilter.audio);
      }
    }
    state.onProjectChanged = scheduleSave;
    unawaited(initializeProject());
  }

  Future<void> initializeProject() async {
    try {
      final storage = await ProjectStorage.open();
      final snapshot = await storage.load();
      if (!mounted) {
        await storage.close();
        return;
      }
      _projectStorage = storage;
      if (snapshot != null) state.restoreFromJson(snapshot);
      state.markSaved();
    } catch (error) {
      showMessage('Could not open project storage: $error');
    } finally {
      if (mounted) {
        setState(() => _busyAction = null);
        final initialFiles = widget.initialFiles;
        if (initialFiles != null && initialFiles.isNotEmpty) {
          unawaited(_importFiles(initialFiles));
        }
      }
    }
  }

  void scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 500), saveProject);
  }

  Future<void> saveProject() async {
    final storage = _projectStorage;
    if (storage == null) return;
    try {
      await storage.save(state);
      if (mounted) state.markSaved();
    } catch (error) {
      showMessage('Could not save project: $error');
    }
  }

  Future<void> importMedia({FileType type = FileType.media}) async {
    if (_busyAction != null) return;
    try {
      final files = await FilePicker.pickFiles(
        type: type,
        dialogTitle: type == FileType.image
            ? 'Choose photos'
            : 'Choose video, audio, or image files',
      );
      if (files.isEmpty || !mounted) return;
      await _importFiles(files);
    } catch (error, stackTrace) {
      debugPrint('Media import failed: $error\n$stackTrace');
      if (mounted) {
        showMessage('Could not import media: ${_friendlyError(error)}');
      }
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _importFiles(List<PlatformFile> files) async {
    if (_busyAction != null || files.isEmpty) return;
    setState(() => _busyAction = 'Importing media...');
    var imported = 0;
    try {
      for (final file in files) {
        final item = await _mediaService.importFile(
          file.xFile.openRead(),
          file.name,
        );
        if (!mounted) return;
        state.addImportedMedia(item);
        imported++;
      }
      if (mounted) {
        showMessage('Imported $imported file${imported == 1 ? '' : 's'}.');
      }
    } catch (error, stackTrace) {
      debugPrint('Media import failed: $error\n$stackTrace');
      if (mounted) {
        showMessage('Could not import media: ${_friendlyError(error)}');
      }
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> exportTimeline() async {
    if (_busyAction != null) return;
    setState(() => _busyAction = 'Exporting...');
    try {
      final path = await _mediaService.exportTimeline(state);
      if (!mounted) return;
      final savedPath = await _mediaService.saveExportAs(path);
      if (!mounted) return;
      showMessage(
        savedPath == null
            ? 'Export saved to $path'
            : 'Export saved to $savedPath',
      );
    } catch (error) {
      if (mounted) showMessage('Could not export project: $error');
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> exportSnapshot() async {
    try {
      final path = await _mediaService.exportSnapshot(state);
      if (mounted) showMessage('Snapshot saved to $path');
    } catch (error) {
      if (mounted) showMessage('Could not save snapshot: $error');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _friendlyError(Object error) {
    final message = error.toString();
    return message.startsWith('Bad state: ')
        ? message.substring('Bad state: '.length)
        : message;
  }

  Future<void> renameProject() async {
    final controller = TextEditingController(text: state.projectName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename project'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Project name'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) state.setProjectName(name);
  }

  void showHelp() => showAboutDialog(
    context: context,
    applicationName: 'EVideoEditor',
    applicationVersion: '1.0.0',
    children: const [
      Text(
        'Import media, arrange clips on the timeline, and export a video or audio file.',
      ),
    ],
  );

  void showFeatureStatus(String feature) =>
      showMessage('$feature is not available yet.');

  Future<void> startNewProjectFromAi() async {
    state.setSidebar(SidebarTab.media);
    setState(() {});
    await importMedia();
  }

  void showMobileEditActions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.panel,
      useSafeArea: true,
      builder: (sheetContext) => Wrap(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Text(
              'Edit clip',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          for (final (label, icon, action)
              in <(String, IconData, VoidCallback)>[
                ('Undo', Icons.undo_rounded, state.undo),
                ('Redo', Icons.redo_rounded, state.redo),
                (
                  'Split at playhead',
                  Icons.call_split_rounded,
                  state.splitAtPlayhead,
                ),
                (
                  'Flip horizontally',
                  Icons.flip_rounded,
                  state.flipSelectedHorizontally,
                ),
                (
                  'Delete selected clip',
                  Icons.delete_outline_rounded,
                  state.deleteSelected,
                ),
              ])
            ListTile(
              leading: Icon(icon, color: AppColors.accentSoft),
              title: Text(label),
              onTap: () {
                Navigator.pop(sheetContext);
                action();
              },
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: Text(
              'Trim and crop are available from the timeline toolbar.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void showMobileAudioTools() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bg,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.62,
        child: Column(
          children: [
            ListTile(
              title: const Text(
                'Audio tools',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: IconButton(
                tooltip: 'Import audio',
                onPressed: () {
                  Navigator.pop(sheetContext);
                  unawaited(importMedia(type: FileType.audio));
                },
                icon: const Icon(Icons.add_rounded),
              ),
            ),
            Expanded(
              child: InspectorPanel(
                state: state,
                onFeatureStatus: showFeatureStatus,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showMobileMediaLibrary() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bg,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * 0.72,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: MediaPanel(state: state, onImport: importMedia),
        ),
      ),
    );
  }

  void closeMobileAiTools() {
    if (widget.initialSidebarTab == SidebarTab.aiTools) {
      Navigator.of(context).maybePop();
    } else {
      state.setSidebar(SidebarTab.media);
      setState(() {});
    }
  }

  void closeMobileElements() {
    state.setSidebar(SidebarTab.media);
    setState(() {});
  }

  void closeMobileEffects() {
    state.setSidebar(SidebarTab.media);
    setState(() {});
  }

  void closeMobileFilters() {
    state.setSidebar(SidebarTab.media);
    setState(() {});
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    state.onProjectChanged = null;
    final storage = _projectStorage;
    if (storage != null) unawaited(storage.close());
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).shortestSide < 600;
    final showMobileAiTools =
        isMobile && state.sidebarTab == SidebarTab.aiTools;
    final showMobileElements =
        isMobile && state.sidebarTab == SidebarTab.elements;
    final showMobileEffects =
        isMobile && state.sidebarTab == SidebarTab.effects;
    final showMobileFilters =
        isMobile && state.sidebarTab == SidebarTab.filters;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space): state.managePlay,
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true):
            state.undo,
        const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
          shift: true,
        ): state.redo,
        const SingleActivator(LogicalKeyboardKey.keyY, control: true):
            state.redo,
        const SingleActivator(LogicalKeyboardKey.delete): state.deleteSelected,
        const SingleActivator(LogicalKeyboardKey.keyS): state.splitAtPlayhead,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: AppColors.bg,
          body: isMobile
              ? showMobileAiTools
                    ? _buildMobileAiToolsPage()
                    : showMobileElements
                    ? _buildMobileElementsPage()
                    : showMobileEffects
                    ? _buildMobileEffectsPage()
                    : showMobileFilters
                    ? _buildMobileFiltersPage()
                    : _buildMobileEditorPage()
              : Column(
                  children: [
                    TopBar(
                      state: state,
                      busy: _busyAction != null,
                      onImport: importMedia,
                      onExport: exportTimeline,
                      onRename: renameProject,
                      onHelp: showHelp,
                      onUndo: state.undo,
                      onRedo: state.redo,
                      onFeatureStatus: showFeatureStatus,
                    ),
                    if (_busyAction != null)
                      LinearProgressIndicator(
                        minHeight: 2,
                        backgroundColor: AppColors.panelAlt,
                        color: AppColors.accent,
                        value: _busyAction == 'Loading project...' ? 0 : null,
                        semanticsLabel: _busyAction,
                      ),
                    Expanded(
                      child: IgnorePointer(
                        ignoring: _busyAction == 'Loading project...',
                        child: buildWorkspace(),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildMobileAiToolsPage() => Column(
    children: [
      SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back',
                onPressed: closeMobileAiTools,
                icon: const Icon(Icons.close_rounded),
              ),
              const Text(
                'AI tools',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              const Icon(Icons.auto_awesome, color: AppColors.accentSoft),
            ],
          ),
        ),
      ),
      if (_busyAction != null)
        LinearProgressIndicator(
          minHeight: 2,
          backgroundColor: AppColors.panelAlt,
          color: AppColors.accent,
          value: _busyAction == 'Loading project...' ? 0 : null,
          semanticsLabel: _busyAction,
        ),
      Expanded(
        child: IgnorePointer(
          ignoring: _busyAction == 'Loading project...',
          child: AiToolsPanel(
            state: state,
            onMessage: showMessage,
            mobile: true,
            onNewProject: () => unawaited(startNewProjectFromAi()),
          ),
        ),
      ),
    ],
  );

  Widget _buildMobileElementsPage() => Column(
    children: [
      SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back to editor',
                onPressed: closeMobileElements,
                icon: const Icon(Icons.close_rounded),
              ),
              const Text(
                'Elements',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              const Icon(Icons.widgets_outlined, color: AppColors.accentSoft),
            ],
          ),
        ),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
          child: const ElementsPanel(),
        ),
      ),
      _buildMobileToolDock(elementsSelected: true),
    ],
  );

  Widget _buildMobileEffectsPage() => Column(
    children: [
      SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back to editor',
                onPressed: closeMobileEffects,
                icon: const Icon(Icons.close_rounded),
              ),
              const Text(
                'Effects',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              const Icon(
                Icons.auto_awesome_outlined,
                color: AppColors.accentSoft,
              ),
            ],
          ),
        ),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
          child: const EffectsPanel(),
        ),
      ),
      _buildMobileToolDock(effectsSelected: true),
    ],
  );

  Widget _buildMobileFiltersPage() => Column(
    children: [
      SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back to editor',
                onPressed: closeMobileFilters,
                icon: const Icon(Icons.close_rounded),
              ),
              const Text(
                'Filters',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              const Icon(
                Icons.filter_vintage_outlined,
                color: AppColors.accentSoft,
              ),
            ],
          ),
        ),
      ),
      const Expanded(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, 4),
          child: FiltersPanel(),
        ),
      ),
      _buildMobileToolDock(filtersSelected: true),
    ],
  );

  Widget _buildMobileEditorPage() => LayoutBuilder(
    builder: (context, constraints) {
      final timelineHeight = (constraints.maxHeight * 0.29)
          .clamp(185.0, 250.0)
          .toDouble();
      return Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 10, 6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Close project',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                  IconButton(
                    tooltip: 'Open media library',
                    onPressed: showMobileMediaLibrary,
                    icon: const Icon(Icons.search_rounded),
                  ),
                  const Spacer(),
                  ListenableBuilder(
                    listenable: state,
                    builder: (context, _) => PopupMenuButton<String>(
                      tooltip: 'Export resolution',
                      color: AppColors.panelAlt,
                      onSelected: state.setResolution,
                      itemBuilder: (context) => [
                        for (final resolution in EditorState.resolutions)
                          PopupMenuItem(
                            value: resolution,
                            child: Text(resolution.toUpperCase()),
                          ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.panelAlt,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          children: [
                            Text(
                              state.resolution.toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 17,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _busyAction == null ? exportTimeline : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: const Text('Export'),
                  ),
                ],
              ),
            ),
          ),
          if (_busyAction != null)
            LinearProgressIndicator(
              minHeight: 2,
              backgroundColor: AppColors.panelAlt,
              color: AppColors.accent,
              value: _busyAction == 'Loading project...' ? 0 : null,
              semanticsLabel: _busyAction,
            ),
          Expanded(
            child: IgnorePointer(
              ignoring: _busyAction == 'Loading project...',
              child: PreviewPanel(
                state: state,
                onSnapshot: exportSnapshot,
                onFeatureStatus: showFeatureStatus,
                mobileLayout: true,
              ),
            ),
          ),
          SizedBox(
            height: timelineHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
              child: TimelinePanel(
                state: state,
                onFeatureStatus: showFeatureStatus,
              ),
            ),
          ),
          _buildMobileToolDock(),
        ],
      );
    },
  );

  Widget _buildMobileToolDock({
    bool elementsSelected = false,
    bool effectsSelected = false,
    bool filtersSelected = false,
  }) => SafeArea(
    top: false,
    child: SizedBox(
      height: 66,
      child: Row(
        children: [
          _MobileDockButton(
            icon: Icons.content_cut_rounded,
            label: 'Edit',
            onTap: showMobileEditActions,
          ),
          _MobileDockButton(
            icon: Icons.music_note_rounded,
            label: 'Audio',
            onTap: showMobileAudioTools,
          ),
          _MobileDockButton(
            icon: Icons.title_rounded,
            label: 'Text',
            onTap: () => showFeatureStatus('Text overlays'),
          ),
          _MobileDockButton(
            icon: Icons.auto_awesome_outlined,
            label: 'Effects',
            selected: effectsSelected,
            onTap: () {
              state.setSidebar(SidebarTab.effects);
              setState(() {});
            },
          ),
          _MobileDockButton(
            icon: Icons.filter_vintage_outlined,
            label: 'Filters',
            selected: filtersSelected,
            onTap: () {
              state.setSidebar(SidebarTab.filters);
              setState(() {});
            },
          ),
          _MobileDockButton(
            icon: Icons.layers_outlined,
            label: 'Overlay',
            onTap: () => showFeatureStatus('Overlays'),
          ),
          _MobileDockButton(
            icon: Icons.widgets_outlined,
            label: 'Elements',
            selected: elementsSelected,
            onTap: () {
              state.setSidebar(SidebarTab.elements);
              setState(() {});
            },
          ),
          _MobileDockButton(
            icon: Icons.closed_caption_outlined,
            label: 'Captions',
            onTap: () {
              state.setSidebar(SidebarTab.aiTools);
              setState(() {});
            },
          ),
        ],
      ),
    ),
  );

  Widget buildWorkspace() => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 1000) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            children: [
              SideRail(
                state: state,
                horizontal: true,
                onFeatureStatus: showFeatureStatus,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: 380, child: _buildLibraryPanel()),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 420,
                        child: PreviewPanel(
                          state: state,
                          onSnapshot: exportSnapshot,
                          onFeatureStatus: showFeatureStatus,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 320,
                        child: InspectorPanel(
                          state: state,
                          onFeatureStatus: showFeatureStatus,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 330,
                        child: TimelinePanel(
                          state: state,
                          onFeatureStatus: showFeatureStatus,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SideRail(state: state, onFeatureStatus: showFeatureStatus),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    flex: 11,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 30, child: _buildLibraryPanel()),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 70,
                          child: PreviewPanel(
                            state: state,
                            onSnapshot: exportSnapshot,
                            onFeatureStatus: showFeatureStatus,
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: constraints.maxWidth >= 1320 ? 280 : 230,
                          child: InspectorPanel(
                            state: state,
                            onFeatureStatus: showFeatureStatus,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    flex: 9,
                    child: TimelinePanel(
                      state: state,
                      onFeatureStatus: showFeatureStatus,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _buildLibraryPanel() => ListenableBuilder(
    listenable: state,
    builder: (context, _) {
      if (state.sidebarTab == SidebarTab.aiTools) {
        return AiToolsPanel(state: state, onMessage: showMessage);
      }
      if (state.sidebarTab == SidebarTab.elements) {
        return const ElementsPanel();
      }
      if (state.sidebarTab == SidebarTab.effects) {
        return const EffectsPanel();
      }
      if (state.sidebarTab == SidebarTab.filters) {
        return const FiltersPanel();
      }
      return MediaPanel(state: state, onImport: importMedia);
    },
  );
}

class _MobileDockButton extends StatelessWidget {
  const _MobileDockButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 62,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? AppColors.accentSoft : AppColors.text,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: selected ? AppColors.accentSoft : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
