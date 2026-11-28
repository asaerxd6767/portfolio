import 'package:material_ui/material_ui.dart';

import '../../../core/animations/fade_in_wrapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/responsive/responsive_builder.dart';

class StatsSection extends StatelessWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = Breakpoints.isMobile(context);

    return FadeInOnScroll(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 9 : 32,
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              title: 'About Me',
              subtitle: 'A quick look at who I am',
            ),
            const SizedBox(height: 24),
            _buildAboutCard(context, isMobile),
            const SizedBox(height: 32),
            isMobile ? _buildMobileGrid(context) : _buildDesktopRow(context),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context, bool isMobile) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: isMobile
          ? Column(
              children: [
                _buildAboutImage(isDark, isMobile),
                const SizedBox(height: 20),
                _buildAboutText(theme, isDark),
              ],
            )
          : Row(
              children: [
                _buildAboutImage(isDark, isMobile),
                const SizedBox(width: 24),
                Expanded(child: _buildAboutText(theme, isDark)),
              ],
            ),
    );
  }

  Widget _buildAboutImage(bool isDark, bool isMobile) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: isMobile ? double.infinity : 220,
        height: isMobile ? 200 : 180,
        child: Image.asset(
          'assets/images/Asser_2.jpg',
          fit: BoxFit.contain,
          alignment: Alignment.center,
          cacheWidth: 400,
          cacheHeight: 400,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: isDark ? const Color(0xFF111827) : const Color(0xFFF3F4F6),
              child: Center(
                child: Icon(
                  Icons.person_outline,
                  size: 48,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAboutText(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Asser Mohammed',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Flutter Developer & CS\\AI Student',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'I am a Computer Science & AI student at Minia National University. '
          'I craft mobile experiences with Flutter, compete in programming '
          'contests (ICPC), and lead technical communities. Passionate about '
          'turning ideas into products that make a difference.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            _Chip(label: 'Flutter Developer'),
            _Chip(label: 'Competitive Programmer'),
            _Chip(label: 'ICPC Mentor'),
            _Chip(label: 'CS & AI Student'),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopRow(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: .horizontal,
      child: Row(
        children: [
          _StatItem(
            label: 'Problems Solved',
            value: '650+',
            icon: Icons.code,
            description: 'Codeforces & LeetCode',
          ),
          const SizedBox(width: 16),
          _StatItem(
            label: 'Students Mentored',
            value: '30+',
            icon: Icons.people_outline,
            description: 'ICPC MNU Community',
          ),
          const SizedBox(width: 16),
          _StatItem(
            label: 'Batch Represented',
            value: '400+',
            icon: Icons.school_outlined,
            description: 'Student Representative',
          ),
          const SizedBox(width: 16),
          _StatItem(
            label: 'Projects Built',
            value: '5+',
            icon: Icons.rocket_launch_outlined,
            description: 'Shipped & In Progress',
          ),
        ],
      ),
    );
  }

  Widget _buildMobileGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        _StatItem(
          label: 'Problems Solved',
          value: '650+',
          icon: Icons.code,
          description: 'Codeforces & LeetCode',
        ),
        _StatItem(
          label: 'Students Mentored',
          value: '30+',
          icon: Icons.people_outline,
          description: 'ICPC MNU Community',
        ),
        _StatItem(
          label: 'Batch Represented',
          value: '400+',
          icon: Icons.school_outlined,
          description: 'Student Representative',
        ),
        _StatItem(
          label: 'Projects Built',
          value: '5+',
          icon: Icons.rocket_launch_outlined,
          description: 'Shipped & In Progress',
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.accent,
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.description,
  });

  final String label;
  final String value;
  final IconData icon;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.accent, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
