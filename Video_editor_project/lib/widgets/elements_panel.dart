import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ElementsPanel extends StatelessWidget {
  const ElementsPanel({super.key});

  static const _sections = [
    _ElementSection(
      title: 'Stock videos',
      icon: Icons.movie_outlined,
      samples: [
        _ElementSample('Landscape', Icons.landscape_outlined),
        _ElementSample('City lights', Icons.location_city_outlined),
        _ElementSample('Ocean', Icons.water_outlined),
        _ElementSample('Flowers', Icons.local_florist_outlined),
      ],
    ),
    _ElementSection(
      title: 'Photos',
      icon: Icons.photo_outlined,
      samples: [
        _ElementSample('Travel', Icons.photo_camera_back_outlined),
        _ElementSample('Nature', Icons.park_outlined),
        _ElementSample('Food', Icons.restaurant_outlined),
        _ElementSample('Architecture', Icons.apartment_outlined),
      ],
    ),
    _ElementSection(
      title: 'AI avatars',
      icon: Icons.face_retouching_natural_outlined,
      samples: [
        _ElementSample('Avatar 01', Icons.person_outline_rounded),
        _ElementSample('Avatar 02', Icons.person_outline_rounded),
        _ElementSample('Avatar 03', Icons.person_outline_rounded),
        _ElementSample('Avatar 04', Icons.person_outline_rounded),
      ],
    ),
    _ElementSection(
      title: 'Stickers',
      icon: Icons.emoji_emotions_outlined,
      samples: [
        _ElementSample('Weather', Icons.cloud_outlined),
        _ElementSample('Celebration', Icons.celebration_outlined),
        _ElementSample('Hearts', Icons.favorite_border_rounded),
        _ElementSample('Labels', Icons.label_outline_rounded),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: Column(
              children: [
                Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.panelAlt,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        color: AppColors.textMuted,
                        size: 19,
                      ),
                      SizedBox(width: 9),
                      Text(
                        'Search elements',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (label, selected) in const [
                        ('All', true),
                        ('Videos', false),
                        ('Photos', false),
                        ('Avatars', false),
                        ('Stickers', false),
                        ('Backgrounds', false),
                      ]) ...[
                        _CategoryChip(label: label, selected: selected),
                        const SizedBox(width: 7),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentDeep,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.accentSoft,
                        size: 17,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Preview catalog. These sample assets are not available to add.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 12),
              children: [
                for (final section in _sections) _SectionRow(section: section),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? AppColors.accentDeep : AppColors.panelAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? AppColors.accent : AppColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.accentSoft : AppColors.textMuted,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({required this.section});

  final _ElementSection section;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 7, 14, 9),
          child: Row(
            children: [
              Icon(section.icon, color: AppColors.accentSoft, size: 17),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  section.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Text(
                'UNAVAILABLE',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 115,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            scrollDirection: Axis.horizontal,
            itemCount: section.samples.length,
            separatorBuilder: (_, _) => const SizedBox(width: 9),
            itemBuilder: (context, index) =>
                _SampleTile(sample: section.samples[index], index: index),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _SampleTile extends StatelessWidget {
  const _SampleTile({required this.sample, required this.index});

  final _ElementSample sample;
  final int index;

  static const _swatches = [
    [Color(0xFF2C3650), Color(0xFF51436E)],
    [Color(0xFF263D48), Color(0xFF42566A)],
    [Color(0xFF47374E), Color(0xFF69506C)],
    [Color(0xFF353B48), Color(0xFF575263)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _swatches[index % _swatches.length];
    return SizedBox(
      width: 112,
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      sample.icon,
                      size: 31,
                      color: AppColors.text.withValues(alpha: 0.85),
                    ),
                  ),
                  Positioned(
                    left: 5,
                    bottom: 5,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.bg.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 3,
                        ),
                        child: Text(
                          'UNAVAILABLE',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 7,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sample.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _ElementSection {
  const _ElementSection({
    required this.title,
    required this.icon,
    required this.samples,
  });

  final String title;
  final IconData icon;
  final List<_ElementSample> samples;
}

class _ElementSample {
  const _ElementSample(this.title, this.icon);

  final String title;
  final IconData icon;
}
