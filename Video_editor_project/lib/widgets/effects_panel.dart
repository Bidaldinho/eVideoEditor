import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class EffectsPanel extends StatefulWidget {
  const EffectsPanel({super.key});

  @override
  State<EffectsPanel> createState() => _EffectsPanelState();
}

class _EffectsPanelState extends State<EffectsPanel> {
  bool _showBodyEffects = false;

  static const _videoSections = [
    _EffectSection('Trending', [
      _EffectSample('Text Firework', Icons.celebration_outlined),
      _EffectSample('Bouncing', Icons.sports_basketball_outlined),
      _EffectSample('Sweet Xmas', Icons.ac_unit_rounded),
      _EffectSample('Glow Burst', Icons.auto_awesome_outlined),
    ]),
    _EffectSection('New Year', [
      _EffectSample('Snow Ring', Icons.blur_circular_outlined),
      _EffectSample('Firework Spark', Icons.flare_rounded),
      _EffectSample('Snow Shard', Icons.diamond_outlined),
      _EffectSample('Confetti Rain', Icons.celebration_outlined),
    ]),
    _EffectSection('Classic', [
      _EffectSample('Colors Off', Icons.palette_outlined),
      _EffectSample('Nine Screens', Icons.grid_view_rounded),
      _EffectSample('Vertical Orbit', Icons.swap_vert_rounded),
      _EffectSample('Cinema', Icons.movie_outlined),
      _EffectSample('Motion Blur', Icons.motion_photos_on_outlined),
    ]),
    _EffectSection('Hits', [
      _EffectSample('Slash Reveal', Icons.bolt_rounded),
      _EffectSample('Cross Split', Icons.call_split_rounded),
      _EffectSample('Flash Merge', Icons.flash_on_rounded),
      _EffectSample('Golden Blink', Icons.light_mode_outlined),
      _EffectSample('Scene Cut', Icons.cut_rounded),
    ]),
    _EffectSection('B.Duck', [
      _EffectSample('B.Duck Trend', Icons.face_retouching_natural_outlined),
      _EffectSample('B.Duck Light', Icons.lightbulb_outline_rounded),
      _EffectSample('B.Duck Spark', Icons.auto_awesome_outlined),
      _EffectSample('B.Duck Pop', Icons.mood_rounded),
    ]),
    _EffectSection('Intro & Outro', [
      _EffectSample('Soft Open', Icons.open_in_full_rounded),
      _EffectSample('Neon Intro', Icons.electric_bolt_rounded),
      _EffectSample('Fade Out', Icons.blur_on_rounded),
      _EffectSample('Film End', Icons.movie_filter_outlined),
    ]),
  ];

  static const _bodySections = [
    _EffectSection('Trending', [
      _EffectSample('Face Light', Icons.face_retouching_natural_outlined),
      _EffectSample('Smooth Skin', Icons.face_outlined),
      _EffectSample('Soft Makeup', Icons.brush_outlined),
      _EffectSample('Portrait Glow', Icons.wb_sunny_outlined),
    ]),
    _EffectSection('Face shape', [
      _EffectSample('Big Head', Icons.face_outlined),
      _EffectSample('Tiny Face', Icons.face_retouching_natural_outlined),
      _EffectSample('Wide Smile', Icons.mood_outlined),
      _EffectSample('Soft Focus', Icons.blur_on_rounded),
    ]),
    _EffectSection('Style', [
      _EffectSample('Warm Portrait', Icons.wb_twilight_outlined),
      _EffectSample('Studio Light', Icons.lightbulb_outline_rounded),
      _EffectSample('Dreamy', Icons.cloud_outlined),
      _EffectSample('Classic Film', Icons.movie_filter_outlined),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final sections = _showBodyEffects ? _bodySections : _videoSections;
    return Panel(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _EffectTab(
                        label: 'Video effects',
                        selected: !_showBodyEffects,
                        onTap: () => setState(() => _showBodyEffects = false),
                      ),
                    ),
                    Expanded(
                      child: _EffectTab(
                        label: 'Body effects',
                        selected: _showBodyEffects,
                        onTap: () => setState(() => _showBodyEffects = true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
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
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Search effects',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (label, icon) in const [
                        ('blur', null),
                        ('Countdown', Icons.local_fire_department_rounded),
                        ('zoom lens', null),
                        ('shake', null),
                        ('retro', null),
                      ]) ...[
                        _EffectChip(label: label, icon: icon),
                        const SizedBox(width: 7),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentDeep,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.accentSoft,
                        size: 15,
                      ),
                      SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          'Effect samples are previews and cannot be applied yet.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 10),
              children: [
                for (final section in sections)
                  _EffectSectionRow(section: section),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EffectTab extends StatelessWidget {
  const _EffectTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.text : AppColors.textMuted;
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          SizedBox(
            height: 34,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Container(
            height: 2,
            width: selected ? 28 : 0,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _EffectChip extends StatelessWidget {
  const _EffectChip({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.panelAlt,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
          ),
          if (icon != null) ...[
            const SizedBox(width: 3),
            Icon(icon, size: 12, color: AppColors.accentSoft),
          ],
        ],
      ),
    );
  }
}

class _EffectSectionRow extends StatelessWidget {
  const _EffectSectionRow({required this.section});

  final _EffectSection section;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 7, 14, 8),
          child: Row(
            children: [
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
          height: 106,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            scrollDirection: Axis.horizontal,
            itemCount: section.samples.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) =>
                _EffectCard(sample: section.samples[index], index: index),
          ),
        ),
        const SizedBox(height: 5),
      ],
    );
  }
}

class _EffectCard extends StatelessWidget {
  const _EffectCard({required this.sample, required this.index});

  final _EffectSample sample;
  final int index;

  static const _swatches = [
    [Color(0xFF353348), Color(0xFF685080)],
    [Color(0xFF2D4650), Color(0xFF53627D)],
    [Color(0xFF4A3B4D), Color(0xFF76545F)],
    [Color(0xFF344A4D), Color(0xFF656287)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _swatches[index % _swatches.length];
    return SizedBox(
      width: 82,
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
                      size: 28,
                      color: AppColors.text.withValues(alpha: 0.9),
                    ),
                  ),
                  Positioned(
                    left: 4,
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bg.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: const Text(
                        'UNAVAILABLE',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 6,
                          fontWeight: FontWeight.w700,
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

class _EffectSection {
  const _EffectSection(this.title, this.samples);

  final String title;
  final List<_EffectSample> samples;
}

class _EffectSample {
  const _EffectSample(this.title, this.icon);

  final String title;
  final IconData icon;
}
