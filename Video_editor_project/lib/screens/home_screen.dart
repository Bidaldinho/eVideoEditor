import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onNewVideo,
    required this.onEditPhoto,
    required this.onOpenAiTools,
    required this.onOpenAudio,
    required this.onContinueEditing,
  });

  final VoidCallback onNewVideo;
  final VoidCallback onEditPhoto;
  final VoidCallback onOpenAiTools;
  final VoidCallback onOpenAudio;
  final VoidCallback onContinueEditing;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  bool _showAllTools = false;

  @override
  Widget build(BuildContext context) {
    final shortcuts = [
      HomeShortcut(
        title: 'Edit photo',
        icon: Icons.photo_camera_back_outlined,
        onTap: widget.onEditPhoto,
      ),
      HomeShortcut(
        title: 'AI tools',
        icon: Icons.auto_awesome_outlined,
        onTap: widget.onOpenAiTools,
      ),
      HomeShortcut(
        title: 'Audio',
        icon: Icons.graphic_eq_rounded,
        onTap: widget.onOpenAudio,
      ),
      HomeShortcut(
        title: 'All tools',
        icon: Icons.grid_view_rounded,
        onTap: () => setState(() => _showAllTools = !_showAllTools),
      ),
    ];

    final allTools = [
      HomeShortcut(
        title: 'Import media',
        icon: Icons.video_library_outlined,
        onTap: widget.onNewVideo,
      ),
      HomeShortcut(
        title: 'Crop & flip',
        icon: Icons.crop_rotate_rounded,
        onTap: widget.onEditPhoto,
      ),
      HomeShortcut(
        title: 'Trim & split',
        icon: Icons.content_cut_rounded,
        onTap: widget.onContinueEditing,
      ),
      HomeShortcut(
        title: 'Audio controls',
        icon: Icons.tune_rounded,
        onTap: widget.onOpenAudio,
      ),
      HomeShortcut(
        title: 'AI Studio',
        icon: Icons.auto_awesome_outlined,
        onTap: widget.onOpenAiTools,
      ),
      HomeShortcut(
        title: 'Export',
        icon: Icons.ios_share_rounded,
        onTap: widget.onContinueEditing,
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.bg,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.bg,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(17, 8, 17, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/editorIcon.png',
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Text(
                      'eVideo',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'About',
                      onPressed: () => showAboutDialog(
                        context: context,
                        applicationName: 'eVideo Editor',
                        applicationVersion: '1.0.0',
                      ),
                      icon: const Icon(
                        Icons.account_circle_outlined,
                        color: AppColors.text,
                        size: 25,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                NewProjectCard(onTap: widget.onNewVideo),
                const SizedBox(height: 17),
                Row(
                  children: [
                    for (var index = 0; index < shortcuts.length; index++) ...[
                      Expanded(child: ShortcutTile(shortcut: shortcuts[index])),
                      if (index != shortcuts.length - 1)
                        const SizedBox(width: 9),
                    ],
                  ],
                ),
                if (_showAllTools) ...[
                  const SizedBox(height: 16),
                  AllToolsGrid(tools: allTools),
                ],
                const SizedBox(height: 32),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Projects',
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ProjectRow(onTap: widget.onContinueEditing),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AllToolsGrid extends StatelessWidget {
  const AllToolsGrid({required this.tools});

  final List<HomeShortcut> tools;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available tools',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tools.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.8,
          ),
          itemBuilder: (context, index) {
            final tool = tools[index];
            return Material(
              color: AppColors.panel,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: tool.onTap,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Icon(tool.icon, color: AppColors.accentSoft, size: 20),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          tool.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class NewProjectCard extends StatelessWidget {
  const NewProjectCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 128,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [AppColors.accent, AppColors.accentSoft],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_box_rounded, color: AppColors.text, size: 34),
                SizedBox(width: 13),
                Text(
                  'New project',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeShortcut {
  const HomeShortcut({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
}

class ShortcutTile extends StatelessWidget {
  const ShortcutTile({required this.shortcut});

  final HomeShortcut shortcut;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: shortcut.onTap,
      borderRadius: BorderRadius.circular(15),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.panel,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: Icon(shortcut.icon, color: AppColors.text, size: 27),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            shortcut.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class ProjectRow extends StatelessWidget {
  const ProjectRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.accentDeep,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.video_library_outlined,
                color: AppColors.accentSoft,
                size: 30,
              ),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Continue editing',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Open your latest project',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
