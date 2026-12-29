import 'package:flutter/material.dart';

import '../models/project_models.dart';
import '../state/editor_state.dart';
import '../theme/app_theme.dart';

class MediaPanel extends StatelessWidget {
  const MediaPanel({super.key, required this.state, required this.onImport});

  final EditorState state;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final items = state.filteredMedia;
        return Panel(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Project Media',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: TextField(
                        onChanged: state.setQuery,
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search media...',
                          hintStyle: const TextStyle(
                            color: AppColors.textMuted,
                          ),
                          prefixIcon: const Icon(Icons.search, size: 18),
                          filled: true,
                          fillColor: AppColors.panelAlt,
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      minimumSize: const Size(0, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: onImport,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Upload'),
                        SizedBox(width: 6),
                        Icon(
                          Icons.keyboard_arrow_down,
                          size: 18,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  PopupMenuButton<bool>(
                    tooltip: 'Sort media',
                    color: AppColors.panelAlt,
                    onSelected: state.setSortByDuration,
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: false, child: Text('Sort by name')),
                      PopupMenuItem(
                        value: true,
                        child: Text('Sort by duration'),
                      ),
                    ],
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: AppColors.panelAlt,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.tune, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final (f, label) in const [
                      (MediaFilter.all, 'All'),
                      (MediaFilter.video, 'Video'),
                      (MediaFilter.audio, 'Audio'),
                      (MediaFilter.images, 'Images'),
                    ])
                      _FilterTab(
                        label: label,
                        selected: state.filter == f,
                        onTap: () => state.setFilter(f),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    mainAxisExtent: 132,
                  ),
                  itemBuilder: (_, i) => _MediaCard(
                    item: items[i],
                    onTap: () => state.addMediaToTimeline(items[i]),
                  ),
                ),
              ),
              Text(
                '${items.length} items',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 24),
        padding: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.accent : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: selected ? AppColors.accentSoft : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _MediaCard extends StatelessWidget {
  const _MediaCard({required this.item, required this.onTap});

  final MediaItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isAudio = item.type == MediaType.audio;
    return Tooltip(
      message: 'Click to add to timeline',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: isAudio
                      ? null
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            item.color,
                            Color.lerp(item.color, Colors.black, 0.6)!,
                          ],
                        ),
                  color: isAudio ? AppColors.accentDeep : null,
                ),
                child: Stack(
                  children: [
                    if (isAudio)
                      const Center(
                        child: Icon(
                          Icons.music_note,
                          size: 32,
                          color: AppColors.accentSoft,
                        ),
                      ),
                    Positioned(
                      left: 8,
                      right: 8,
                      bottom: 6,
                      child: Row(
                        children: [
                          Icon(
                            isAudio ? null : Icons.videocam_outlined,
                            size: 14,
                            color: Colors.white,
                          ),
                          const Spacer(),
                          Text(
                            mmss(item.duration),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
  }
}
