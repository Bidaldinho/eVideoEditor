import 'package:flutter/material.dart';

import '../state/editor_state.dart';
import '../theme/app_theme.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.state,
    required this.busy,
    required this.onImport,
    required this.onExport,
    required this.onRename,
    required this.onHelp,
    required this.onUndo,
    required this.onRedo,
    required this.onFeatureStatus,
  });

  final EditorState state;
  final bool busy;
  final VoidCallback onImport;
  final VoidCallback onExport;
  final VoidCallback onRename;
  final VoidCallback onHelp;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final ValueChanged<String> onFeatureStatus;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: constraints.maxWidth < 1500 ? 1500 : constraints.maxWidth,
              child: ListenableBuilder(
                listenable: state,
                builder: (context, _) {
                  final time = state.lastSaved;
                  final savedAt =
                      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                  return Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.asset(
                          'assets/images/editorIcon.png',
                          width: 26,
                          height: 26,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'EVideoEditor',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 16),
                      _Menu(
                        label: 'File',
                        items: const [
                          ('import', 'Import media'),
                          ('export', 'Export project'),
                        ],
                        onSelected: (value) {
                          if (value == 'import') onImport();
                          if (value == 'export') onExport();
                        },
                      ),
                      _Menu(
                        label: 'Edit',
                        items: const [
                          ('undo', 'Undo'),
                          ('redo', 'Redo'),
                          ('split', 'Split at playhead'),
                          ('delete', 'Delete selected clip'),
                        ],
                        onSelected: (value) {
                          switch (value) {
                            case 'undo':
                              onUndo();
                            case 'redo':
                              onRedo();
                            case 'split':
                              state.splitAtPlayhead();
                            case 'delete':
                              state.deleteSelected();
                          }
                        },
                      ),
                      _Menu(
                        label: 'View',
                        items: const [
                          ('fit', 'Fit timeline'),
                          ('fullscreen', 'Fullscreen preview'),
                        ],
                        onSelected: (value) => onFeatureStatus(value),
                      ),
                      _Menu(
                        label: 'Help',
                        items: const [('about', 'About EVideoEditor')],
                        onSelected: (_) => onHelp(),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: AppColors.accentSoft,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Autosaved $savedAt',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: onRename,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Text(
                                state.projectName,
                                style: const TextStyle(fontSize: 13),
                              ),
                              const Icon(Icons.edit_outlined, size: 14),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => onFeatureStatus('Pro subscription'),
                        child: const _ProBadge(),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: busy ? null : onExport,
                        child: Text(
                          busy ? 'Working...' : 'Export',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 12),
                      PopupMenuButton<String>(
                        tooltip: 'Project options',
                        color: AppColors.panelAlt,
                        onSelected: (value) {
                          if (value == 'rename') onRename();
                          if (value == 'help') onHelp();
                          if (value == 'location') {
                            onFeatureStatus('Open export folder');
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'rename',
                            child: Text('Rename project'),
                          ),
                          PopupMenuItem(
                            value: 'location',
                            child: Text('Export location'),
                          ),
                          PopupMenuItem(value: 'help', child: Text('About')),
                        ],
                        child: const CircleAvatar(
                          radius: 17,
                          backgroundColor: AppColors.panelAlt,
                          child: Icon(Icons.person, size: 20),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({
    required this.label,
    required this.items,
    required this.onSelected,
  });

  final String label;
  final List<(String, String)> items;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: label,
      color: AppColors.panelAlt,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final (value, title) in items)
          PopupMenuItem(value: value, child: Text(title)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      ),
    );
  }
}

class _ProBadge extends StatelessWidget {
  const _ProBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.panelAlt,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium, size: 16, color: AppColors.gold),
          SizedBox(width: 8),
          Text('Pro', style: TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
