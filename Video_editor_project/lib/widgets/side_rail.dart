import 'package:flutter/material.dart';

import '../models/project_models.dart';
import '../state/editor_state.dart';
import '../theme/app_theme.dart';

class SideRail extends StatelessWidget {
  const SideRail({
    super.key,
    required this.state,
    required this.onFeatureStatus,
    this.horizontal = false,
  });

  final EditorState state;
  final ValueChanged<String> onFeatureStatus;
  final bool horizontal;

  static const _items = <(SidebarTab, IconData, String)>[
    (SidebarTab.media, Icons.perm_media_rounded, 'Media'),
    (SidebarTab.aiTools, Icons.auto_awesome, 'AI Tools'),
    (SidebarTab.text, Icons.title, 'Text'),
    (SidebarTab.elements, Icons.category_outlined, 'Elements'),
    (SidebarTab.effects, Icons.auto_awesome_outlined, 'Effects'),
    (SidebarTab.transitions, Icons.compare, 'Transitions'),
    (SidebarTab.filters, Icons.filter_vintage_outlined, 'Filters'),
    (SidebarTab.audio, Icons.music_note_outlined, 'Audio'),
    (SidebarTab.more, Icons.more_horiz, 'More'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: horizontal ? null : 80,
      height: horizontal ? 72 : null,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final buttons = [
            for (final (tab, icon, label) in _items)
              _RailButton(
                icon: icon,
                label: label,
                selected: state.sidebarTab == tab,
                onTap: () {
                  state.setSidebar(tab);
                  if (tab == SidebarTab.audio) {
                    state.setFilter(MediaFilter.audio);
                  } else if (tab == SidebarTab.media) {
                    state.setFilter(MediaFilter.all);
                  } else if (tab != SidebarTab.aiTools &&
                      tab != SidebarTab.elements &&
                      tab != SidebarTab.effects &&
                      tab != SidebarTab.filters) {
                    onFeatureStatus('$label tools');
                  }
                },
              ),
          ];
          if (horizontal) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: buttons),
            );
          }
          return SingleChildScrollView(child: Column(children: buttons));
        },
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accentSoft : AppColors.textMuted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 72,
          width: 80,
          decoration: BoxDecoration(
            color: selected ? AppColors.panel : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: color),
              const SizedBox(height: 6),
              Text(label, style: TextStyle(fontSize: 12, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
