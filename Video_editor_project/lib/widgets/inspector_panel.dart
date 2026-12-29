import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/project_models.dart';
import '../state/editor_state.dart';
import '../theme/app_theme.dart';

class InspectorPanel extends StatefulWidget {
  const InspectorPanel({
    super.key,
    required this.state,
    required this.onFeatureStatus,
  });

  final EditorState state;
  final ValueChanged<String> onFeatureStatus;

  @override
  State<InspectorPanel> createState() => _InspectorPanelState();
}

class _InspectorPanelState extends State<InspectorPanel> {
  String _category = 'Audio';
  bool _voiceChanger = false;

  static const _categories = <(String, IconData)>[
    ('Basic', Icons.tune_rounded),
    ('Background', Icons.wallpaper_outlined),
    ('Smart tools', Icons.auto_awesome_outlined),
    ('Audio', Icons.music_note_rounded),
    ('Animation', Icons.animation_rounded),
    ('Speed', Icons.speed_rounded),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.state,
    builder: (context, _) {
      final selected = widget.state.selectedClip;
      final audioClip = selected != null &&
          widget.state.canAdjustSelectedClipAudio;
      return Row(
        children: [
          Expanded(
            child: Panel(
              padding: const EdgeInsets.all(14),
              child: _category == 'Audio'
                  ? _buildAudioPanel(selected, audioClip)
                  : Center(
                      child: Text(
                        '$_category controls are not available yet.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 52,
            decoration: BoxDecoration(
              color: AppColors.panel,
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final (label, icon) in _categories)
                  _CategoryButton(
                    label: label,
                    icon: icon,
                    selected: label == _category,
                    onTap: () {
                      setState(() {
                        _category = label;
                        _voiceChanger = false;
                      });
                      if (label != 'Audio') {
                        widget.onFeatureStatus('$label properties');
                      }
                    },
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );

  Widget _buildAudioPanel(TimelineClip? clip, bool audioClip) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Audio',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
            IconButton(
              tooltip: 'Deselect clip',
              visualDensity: VisualDensity.compact,
              onPressed: () => widget.state.select(null),
              icon: const Icon(Icons.close, size: 18),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _subtab('Basic', selected: !_voiceChanger)),
            Expanded(
              child: _subtab('Voice changer', selected: _voiceChanger),
            ),
          ],
        ),
        const Divider(height: 24),
        if (!audioClip || clip == null)
          const Expanded(
            child: Center(
              child: Text(
                'Select an audio clip or a video clip with sound.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          )
        else if (_voiceChanger)
          const Expanded(
            child: Center(
              child: Text(
                'Voice changer is not available yet.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          )
        else
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _sectionTitle('Volume'),
                Row(
                  children: [
                    Expanded(
                      child: Slider(
                        min: -60,
                        max: 6,
                        divisions: 66,
                        value: clip.audioGainDb.clamp(-60, 6),
                        onChangeStart: (_) => widget.state.beginEdit(),
                        onChanged: widget.state.setSelectedClipAudioGainDb,
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${clip.audioGainDb.round()} dB',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                _sectionTitle('Fade in and out'),
                _fadeControl(
                  'Fade-in duration',
                  clip.audioFadeIn,
                  (value) => widget.state.setSelectedClipAudioFadeIn(value),
                  clip,
                ),
                const SizedBox(height: 8),
                _fadeControl(
                  'Fade-out duration',
                  clip.audioFadeOut,
                  (value) => widget.state.setSelectedClipAudioFadeOut(value),
                  clip,
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Noise reduction',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Switch.adaptive(
                      value: clip.noiseReduction,
                      onChanged: (value) {
                        widget.state.beginEdit();
                        widget.state.setSelectedClipNoiseReduction(value);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _subtab(String label, {required bool selected}) => InkWell(
    onTap: () => setState(() => _voiceChanger = label == 'Voice changer'),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: selected ? AppColors.panelAlt : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: selected ? AppColors.text : AppColors.textMuted,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    ),
  );

  Widget _sectionTitle(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      label,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
  );

  Widget _fadeControl(
    String label,
    Duration current,
    ValueChanged<Duration> onChanged,
    TimelineClip clip,
  ) {
    final maxSeconds = math.min(
      5.0,
      clip.duration.inMilliseconds / Duration.millisecondsPerSecond,
    );
    final safeMax = math.max(maxSeconds, 0.1);
    final value = (current.inMilliseconds / Duration.millisecondsPerSecond)
        .clamp(0, safeMax)
        .toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        Row(
          children: [
            Expanded(
              child: Slider(
                min: 0,
                max: safeMax,
                divisions: (safeMax * 10).round(),
                value: value,
                onChangeStart: (_) => widget.state.beginEdit(),
                onChanged: (seconds) => onChanged(
                  Duration(milliseconds: (seconds * 1000).round()),
                ),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '${value.toStringAsFixed(1)} s',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accentSoft : AppColors.textMuted;
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Column(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 8, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
