import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FiltersPanel extends StatelessWidget {
  const FiltersPanel({super.key});

  static const _sections = [
    _FilterSection('Featured', [
      _FilterSample('Classic MV', Icons.person_rounded),
      _FilterSample('Summer Glow', Icons.wb_sunny_rounded),
      _FilterSample('Bare Skin', Icons.face_rounded),
      _FilterSample('Filmic Haze', Icons.landscape_rounded),
      _FilterSample('Plum Haze', Icons.local_florist_rounded),
    ]),
    _FilterSection('Christmas', [
      _FilterSample('Polar Spark', Icons.ac_unit_rounded),
      _FilterSample('Toasty Xmas', Icons.park_rounded),
      _FilterSample('Old Xmas', Icons.park_rounded),
      _FilterSample('Dusk Stars', Icons.nights_stay_rounded),
      _FilterSample('Pinegreen', Icons.forest_rounded),
    ], icon: Icons.park_rounded),
    _FilterSection('New Year', [
      _FilterSample('Hyperspeed', Icons.speed_rounded),
      _FilterSample('Desert Heat', Icons.wb_sunny_rounded),
      _FilterSample('Azure Morning', Icons.face_rounded),
      _FilterSample('California', Icons.landscape_rounded),
      _FilterSample('Fresh Air', Icons.face_rounded),
    ]),
    _FilterSection('Hits', [
      _FilterSample('Hollywood', Icons.face_rounded),
      _FilterSample('Clear II', Icons.waves_rounded),
      _FilterSample('Colorful Us', Icons.palette_rounded),
      _FilterSample('Pink Fuzz', Icons.face_rounded),
      _FilterSample('Physique', Icons.person_rounded),
    ]),
    _FilterSection('Life', [
      _FilterSample('Azure Classic', Icons.person_rounded),
      _FilterSample('Honeyed', Icons.face_rounded),
      _FilterSample('Industrial', Icons.person_rounded),
      _FilterSample('Street Flash', Icons.person_rounded),
      _FilterSample('Dark Oak', Icons.face_rounded),
    ]),
    _FilterSection('Landscape', [
      _FilterSample('Italian Coast', Icons.cottage_rounded),
      _FilterSample('Italian Sun', Icons.wb_sunny_rounded),
      _FilterSample('Brass Night', Icons.nightlight_round),
      _FilterSample('Soft Gray', Icons.cloud_rounded),
      _FilterSample('Deep Ocean', Icons.water_rounded),
    ]),
    _FilterSection('Portrait', [
      _FilterSample('Soft Portrait', Icons.face_rounded),
      _FilterSample('Warm Skin', Icons.person_rounded),
      _FilterSample('Dream Tone', Icons.face_rounded),
      _FilterSample('Studio', Icons.person_rounded),
      _FilterSample('Classic', Icons.face_rounded),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        children: [
          for (final (index, section) in _sections.indexed)
            _FilterSectionRow(section: section, sectionIndex: index),
        ],
      ),
    );
  }
}

class _FilterSectionRow extends StatelessWidget {
  const _FilterSectionRow({required this.section, required this.sectionIndex});

  final _FilterSection section;
  final int sectionIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 9),
          child: Row(
            children: [
              if (section.icon != null) ...[
                Icon(section.icon, size: 15, color: AppColors.accentSoft),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  section.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Text(
                'View all',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 101,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            scrollDirection: Axis.horizontal,
            itemCount: section.samples.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) => _FilterCard(
              sample: section.samples[index],
              colorIndex: sectionIndex * 3 + index,
            ),
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _FilterCard extends StatelessWidget {
  const _FilterCard({required this.sample, required this.colorIndex});

  final _FilterSample sample;
  final int colorIndex;

  static const _swatches = [
    [Color(0xFF695E4D), Color(0xFFB88C68)],
    [Color(0xFF6D5442), Color(0xFFD8B889)],
    [Color(0xFF3D4652), Color(0xFF90796F)],
    [Color(0xFF41616A), Color(0xFFBAC6B5)],
    [Color(0xFF594F61), Color(0xFFB18A91)],
    [Color(0xFF435D4D), Color(0xFFADB78C)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _swatches[colorIndex % _swatches.length];
    return SizedBox(
      width: 70,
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
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      sample.icon,
                      size: 32,
                      color: AppColors.text.withValues(alpha: 0.9),
                    ),
                  ),
                  Positioned(
                    left: 3,
                    bottom: 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.bg.withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 2,
                        ),
                        child: Text(
                          'UNAVAILABLE',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 5,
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
            style: const TextStyle(color: AppColors.textMuted, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _FilterSection {
  const _FilterSection(this.title, this.samples, {this.icon});

  final String title;
  final List<_FilterSample> samples;
  final IconData? icon;
}

class _FilterSample {
  const _FilterSample(this.title, this.icon);

  final String title;
  final IconData icon;
}
