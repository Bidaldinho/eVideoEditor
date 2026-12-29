import 'package:flutter/material.dart';

import '../state/editor_state.dart';
import '../theme/app_theme.dart';

class AiToolsPanel extends StatelessWidget {
  const AiToolsPanel({
    super.key,
    required this.state,
    required this.onMessage,
    this.mobile = false,
    this.onNewProject,
  });

  final EditorState state;
  final ValueChanged<String> onMessage;
  final bool mobile;
  final VoidCallback? onNewProject;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => mobile
        ? _buildMobile(context)
        : Panel(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: AppColors.accentSoft),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'AI Studio',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.accentDeep,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: Text(
                          'PREVIEW',
                          style: TextStyle(
                            color: AppColors.accentSoft,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Creator tools inspired by popular video editors.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.panelAlt,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        size: 18,
                        color: AppColors.accentSoft,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'AI models are not connected. Model-based tools are unavailable, '
                          'and this preview does not upload your media.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'TOOLS',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _ToolCard(
                        icon: Icons.closed_caption_outlined,
                        title: 'Auto captions',
                        description:
                            'Transcribe speech and create timed subtitles.',
                        available: false,
                        onTap: () => _showUnavailableTool(
                          context,
                          'Auto captions',
                          'Transcribe speech and create timed subtitles.',
                        ),
                      ),
                      _ToolCard(
                        icon: Icons.record_voice_over_outlined,
                        title: 'Text to speech',
                        description:
                            'Turn a script into a natural-sounding voiceover.',
                        available: false,
                        onTap: () => _showUnavailableTool(
                          context,
                          'Text to speech',
                          'Turn a script into a natural-sounding voiceover.',
                        ),
                      ),
                      _ToolCard(
                        icon: Icons.person_remove_outlined,
                        title: 'Background removal',
                        description:
                            'Separate a subject from its video background.',
                        available: false,
                        onTap: () => _showUnavailableTool(
                          context,
                          'Background removal',
                          'Separate a subject from its video background.',
                        ),
                      ),
                      _ToolCard(
                        icon: Icons.graphic_eq_rounded,
                        title: 'Voice enhancement',
                        description:
                            'Apply local FFmpeg noise reduction to the selected clip.',
                        available: true,
                        actionLabel: 'Clean selected audio',
                        enabled:
                            state.canAdjustSelectedClipAudio &&
                            !(state.selectedClip?.noiseReduction ?? false),
                        disabledLabel: state.canAdjustSelectedClipAudio
                            ? 'Noise reduction enabled'
                            : 'Select an audio clip',
                        onPressed: _enhanceSelectedAudio,
                        onTap: _enhanceSelectedAudio,
                      ),
                      _ToolCard(
                        icon: Icons.crop,
                        title: 'Auto reframe',
                        description:
                            'Choose a social aspect preset; framing stays centered.',
                        available: true,
                        actionLabel: 'Choose aspect',
                        onPressed: () => _chooseAspect(context),
                        onTap: () => _chooseAspect(context),
                      ),
                      _ToolCard(
                        icon: Icons.content_cut,
                        title: 'Smart editing',
                        description: 'Find silences and suggest tighter cuts.',
                        available: false,
                        onTap: () => _showUnavailableTool(
                          context,
                          'Smart editing',
                          'Find silences and suggest tighter cuts.',
                        ),
                      ),
                      _ToolCard(
                        icon: Icons.movie_creation_outlined,
                        title: 'Script to video',
                        description:
                            'Generate a video draft from a prompt or script.',
                        available: false,
                        onTap: () => _showUnavailableTool(
                          context,
                          'Script to video',
                          'Generate a video draft from a prompt or script.',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
  );

  Widget _buildMobile(BuildContext context) {
    final sections = [
      _MobileAiToolSection(
        title: 'Quick actions',
        tools: [
          _MobileAiTool(
            title: 'Voice enhancement',
            icon: Icons.graphic_eq_rounded,
            available: true,
            onTap: _enhanceSelectedAudio,
          ),
          _MobileAiTool(
            title: 'Auto reframe',
            icon: Icons.crop,
            available: true,
            onTap: () => _chooseAspect(context),
          ),
        ],
      ),
      _MobileAiToolSection(
        title: 'AI tools',
        tools: [
          _unavailableTool(
            context,
            'Auto captions',
            Icons.closed_caption_outlined,
            'Transcribe speech and create timed subtitles.',
          ),
          _unavailableTool(
            context,
            'Text to speech',
            Icons.record_voice_over_outlined,
            'Turn a script into a natural-sounding voiceover.',
          ),
          _unavailableTool(
            context,
            'Smart editing',
            Icons.content_cut_rounded,
            'Find silences and suggest tighter cuts.',
          ),
          _unavailableTool(
            context,
            'Script to video',
            Icons.movie_creation_outlined,
            'Generate a video draft from a prompt or script.',
          ),
          _unavailableTool(
            context,
            'Video upscaler',
            Icons.hd_outlined,
            'Improve video resolution and restore detail.',
          ),
          _unavailableTool(
            context,
            'AI dubbing',
            Icons.translate_rounded,
            'Translate and dub speech into another language.',
          ),
        ],
      ),
      _MobileAiToolSection(
        title: 'Photo editing',
        tools: [
          _unavailableTool(
            context,
            'Background removal',
            Icons.person_remove_outlined,
            'Separate a subject from its background.',
          ),
          _unavailableTool(
            context,
            'Object removal',
            Icons.auto_fix_high_outlined,
            'Remove unwanted objects from an image.',
          ),
          _unavailableTool(
            context,
            'AI expand',
            Icons.open_in_full_rounded,
            'Extend an image beyond its original edges.',
          ),
          _unavailableTool(
            context,
            'Text to image',
            Icons.image_outlined,
            'Create an image from a text prompt.',
          ),
        ],
      ),
    ];

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.panelAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.accentSoft,
                        size: 19,
                      ),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'AI models are not connected. AI-only tools are previews '
                          'and will not process media yet.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                for (final section in sections) ...[
                  _MobileAiToolGrid(section: section),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: onNewProject,
                icon: const Icon(Icons.add_rounded),
                label: const Text('New project'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  _MobileAiTool _unavailableTool(
    BuildContext context,
    String title,
    IconData icon,
    String description,
  ) {
    return _MobileAiTool(
      title: title,
      icon: icon,
      available: false,
      onTap: () => _showUnavailableTool(context, title, description),
    );
  }

  void _enhanceSelectedAudio() {
    if (!state.canAdjustSelectedClipAudio) {
      onMessage('Select an audio clip or a video clip with audio first.');
      return;
    }
    if (state.selectedClip?.noiseReduction ?? false) {
      onMessage('Noise reduction is already enabled for this clip.');
      return;
    }
    state
      ..beginEdit()
      ..setSelectedClipNoiseReduction(true);
    onMessage('Local noise reduction enabled for the selected clip.');
  }

  Future<void> _chooseAspect(BuildContext context) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Reframe for a platform'),
        children: [
          for (final (label, description) in const [
            ('9:16', 'Portrait · Shorts, Reels, TikTok'),
            ('1:1', 'Square · social feed'),
            ('4:5', 'Portrait feed'),
            ('16:9', 'Widescreen · YouTube'),
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, label),
              child: Row(
                children: [
                  SizedBox(
                    width: 52,
                    child: Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      description,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (state.aspectLabel == label)
                    const Icon(
                      Icons.check,
                      size: 18,
                      color: AppColors.accentSoft,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
    if (selected == null) return;
    state.setAspect(selected);
    onMessage(
      'Project aspect set to $selected. Subject tracking is not available.',
    );
  }

  void _showUnavailableTool(
    BuildContext context,
    String title,
    String description,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(
          '$description\n\nAn AI model integration is required. '
          'No provider is connected in this preview, so this tool cannot '
          'process media yet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.available,
    this.actionLabel,
    this.enabled = true,
    this.disabledLabel,
    required this.onTap,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool available;
  final String? actionLabel;
  final bool enabled;
  final String? disabledLabel;
  final VoidCallback onTap;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: AppColors.panelAlt,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: AppColors.accentSoft),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          available ? 'LOCAL' : 'AI NEEDED',
                          style: TextStyle(
                            color: available
                                ? AppColors.accentSoft
                                : AppColors.textMuted,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (available)
                      TextButton(
                        onPressed: enabled ? onPressed : null,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 30),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          enabled
                              ? actionLabel!
                              : disabledLabel ?? actionLabel!,
                          style: const TextStyle(fontSize: 11),
                        ),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Text(
                          'Requires an AI model integration',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _MobileAiToolSection {
  const _MobileAiToolSection({required this.title, required this.tools});

  final String title;
  final List<_MobileAiTool> tools;
}

class _MobileAiTool {
  const _MobileAiTool({
    required this.title,
    required this.icon,
    required this.available,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool available;
  final VoidCallback onTap;
}

class _MobileAiToolGrid extends StatelessWidget {
  const _MobileAiToolGrid({required this.section});

  final _MobileAiToolSection section;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: section.tools.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisExtent: 118,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final tool = section.tools[index];
            return InkWell(
              onTap: tool.onTap,
              borderRadius: BorderRadius.circular(13),
              child: Column(
                children: [
                  Container(
                    height: 82,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          tool.icon,
                          size: 27,
                          color: tool.available
                              ? AppColors.accentSoft
                              : AppColors.text,
                        ),
                        Positioned(
                          top: 5,
                          right: 5,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: tool.available
                                  ? AppColors.accentDeep
                                  : AppColors.panelAlt,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 3,
                              ),
                              child: Text(
                                tool.available ? 'LOCAL' : 'AI NEEDED',
                                style: TextStyle(
                                  color: tool.available
                                      ? AppColors.accentSoft
                                      : AppColors.textMuted,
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
                  const SizedBox(height: 5),
                  Text(
                    tool.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
