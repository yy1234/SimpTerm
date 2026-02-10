import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/core/theme/design_tokens.dart';
import 'package:simptem/core/theme/terminal_theme.dart';
import 'package:simptem/features/sftp/presentation/sftp_page.dart';
import 'package:simptem/features/snippets/presentation/snippet_page.dart';
import 'package:simptem/l10n/app_localizations.dart';

/// Profile 主页面：只展示入口，具体功能下沉到二级页面。
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    final gradientColors = isDark
        ? const [Color(0xFF0A1023), Color(0xFF141F3B), Color(0xFF0B1124)]
        : [
            theme.colorScheme.surfaceContainerLowest,
            theme.colorScheme.surfaceContainerLow,
            theme.colorScheme.surfaceContainerLowest,
          ];

    return Scaffold(
      body: Container(
        key: const Key('profile-gradient-bg'),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientColors,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -100,
              child: _GlowOrb(
                size: 260,
                color: theme.colorScheme.primary.withAlpha(isDark ? 90 : 50),
              ),
            ),
            Positioned(
              top: 120,
              left: -130,
              child: _GlowOrb(
                size: 240,
                color: Colors.indigo.withAlpha(isDark ? 70 : 35),
              ),
            ),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.xxxl,
                ),
                children: [
                  Text(
                    loc.profileTitle,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _ProfileEntryTile(
                    tileKey: const Key('profile-account-tile'),
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.mdAll,
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.primary.withBlue(255),
                          ],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Y',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: 'com.yangyangyangyang@g...',
                    subtitle: loc.profileAccountSubtitle,
                    onTap: () => _open(context, const _AccountCenterPage()),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ProfileEntryTile(
                    leading: _LeadingIcon(
                      icon: Icons.terminal_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: loc.profileSshId,
                    onTap: () => _open(context, const _SshIdPage()),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ProfileEntryTile(
                    leading: _LeadingIcon(
                      icon: Icons.settings,
                      color: theme.colorScheme.primary,
                    ),
                    title: loc.settingsTitle,
                    onTap: () => _open(context, const _SettingsDetailPage()),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ProfileEntryTile(
                    leading: _LeadingIcon(
                      icon: Icons.code_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: 'Snippets',
                    subtitle: 'Quick command launcher',
                    onTap: () => _open(context, const SnippetPage()),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ProfileEntryTile(
                    leading: _LeadingIcon(
                      icon: Icons.folder_open_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: 'SFTP Files',
                    subtitle: 'File browser prototype',
                    onTap: () => _open(context, const SftpPage()),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ProfileEntryTile(
                    leading: _LeadingIcon(
                      icon: Icons.help_outline,
                      color: theme.colorScheme.primary,
                    ),
                    title: loc.profileHelpFeedback,
                    onTap: () => _open(context, const _HelpFeedbackPage()),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _PromoCard(
                    cardKey: const Key('profile-promo-card'),
                    buttonKey: const Key('profile-promo-button'),
                    title: loc.profileDiscordTitle,
                    subtitle: loc.profileDiscordSubtitle,
                    buttonText: loc.profileShareFeedback,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, Widget page) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(color: color, blurRadius: 120, spreadRadius: 20),
          ],
        ),
      ),
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _LeadingIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withAlpha(40),
        borderRadius: AppRadius.mdAll,
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _ProfileEntryTile extends StatelessWidget {
  final Key? tileKey;
  final Widget leading;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _ProfileEntryTile({
    this.tileKey,
    required this.leading,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ClipRRect(
      key: tileKey,
      borderRadius: AppRadius.lgAll,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: isDark
              ? const Color(0xCC1A2239)
              : theme.colorScheme.surface.withAlpha(235),
          borderRadius: AppRadius.lgAll,
          child: InkWell(
            borderRadius: AppRadius.lgAll,
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                borderRadius: AppRadius.lgAll,
                border: Border.all(
                  color: isDark
                      ? Colors.white.withAlpha(32)
                      : theme.colorScheme.outlineVariant,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 38 : 12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? Colors.white.withAlpha(168)
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: isDark
                        ? Colors.white.withAlpha(150)
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  final Key? cardKey;
  final Key? buttonKey;
  final String title;
  final String subtitle;
  final String buttonText;

  const _PromoCard({
    this.cardKey,
    this.buttonKey,
    required this.title,
    required this.subtitle,
    required this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ClipRRect(
      key: cardKey,
      borderRadius: AppRadius.lgAll,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgAll,
            border: Border.all(
              color: isDark
                  ? Colors.white.withAlpha(32)
                  : theme.colorScheme.outlineVariant,
            ),
            color: isDark
                ? const Color(0xCC1A2239)
                : theme.colorScheme.surface.withAlpha(235),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 40 : 10),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.discord_rounded, color: theme.colorScheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? Colors.white
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? Colors.white.withAlpha(170)
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: buttonKey,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context)!.profileComingSoon,
                        ),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.mdAll,
                    ),
                  ),
                  child: Text(buttonText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountCenterPage extends StatelessWidget {
  const _AccountCenterPage();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return _SecondaryScaffold(
      title: loc.profileAccountCenterTitle,
      children: [
        _SimpleEntry(
          icon: Icons.security_outlined,
          title: loc.sectionSecurity,
          onTap: () => _showComingSoon(context),
        ),
        _SimpleEntry(
          icon: Icons.cloud_outlined,
          title: loc.profileCloudSync,
          onTap: () => _showComingSoon(context),
        ),
        _SimpleEntry(
          icon: Icons.workspace_premium_outlined,
          title: loc.profileSubscription,
          onTap: () => _showComingSoon(context),
        ),
      ],
    );
  }
}

class _SshIdPage extends StatelessWidget {
  const _SshIdPage();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return _SecondaryScaffold(
      title: loc.profileSshIdTitle,
      children: [
        _SimpleEntry(
          icon: Icons.key_outlined,
          title: loc.profileSshId,
          subtitle: loc.profileComingSoon,
          onTap: () => _showComingSoon(context),
        ),
      ],
    );
  }
}

class _HelpFeedbackPage extends StatelessWidget {
  const _HelpFeedbackPage();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return _SecondaryScaffold(
      title: loc.profileHelpTitle,
      children: [
        _SimpleEntry(
          icon: Icons.article_outlined,
          title: loc.profileFaq,
          onTap: () => _showComingSoon(context),
        ),
        _SimpleEntry(
          icon: Icons.support_agent_outlined,
          title: loc.profileContactSupport,
          onTap: () => _showComingSoon(context),
        ),
      ],
    );
  }
}

/// 二级设置页：承载原来的主题、语言、终端与安全配置。
class _SettingsDetailPage extends ConsumerWidget {
  const _SettingsDetailPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);
    final loc = AppLocalizations.of(context)!;

    return _SecondaryScaffold(
      title: loc.settingsTitle,
      children: [
        _SectionHeader(title: loc.sectionAppearance),
        const SizedBox(height: AppSpacing.sm),
        _SettingsTile(
          icon: Icons.brightness_6_outlined,
          title: loc.settingsThemeLabel,
          trailing: SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(loc.themeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(loc.themeLight),
              ),
              ButtonSegment(value: ThemeMode.dark, label: Text(loc.themeDark)),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (value) => controller.setThemeMode(value.first),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _SettingsTile(
          icon: Icons.language_outlined,
          title: loc.settingsLanguageLabel,
          trailing: SegmentedButton<Locale>(
            segments: [
              ButtonSegment(
                value: const Locale('en'),
                label: Text(loc.languageEnglish),
              ),
              ButtonSegment(
                value: const Locale('zh'),
                label: Text(loc.languageChinese),
              ),
            ],
            selected: {settings.locale},
            onSelectionChanged: (value) => controller.setLocale(value.first),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _SectionHeader(title: loc.sectionTerminal),
        const SizedBox(height: AppSpacing.sm),
        _SettingsTile(
          icon: Icons.palette_outlined,
          title: loc.settingsTerminalTheme,
          subtitle: _terminalThemeLabel(
            loc: loc,
            themeId: settings.terminalThemeId,
            appBrightness: Theme.of(context).brightness,
          ),
          onTap: () => _showTerminalThemePicker(
            context,
            loc: loc,
            currentThemeId: settings.terminalThemeId,
            onSelected: controller.setTerminalThemeId,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _SettingsTile(
          icon: Icons.format_size_outlined,
          title: loc.settingsFontSize,
          subtitle: settings.terminalFontSize.toStringAsFixed(0),
          onTap: () => _showTerminalFontSizePicker(
            context,
            loc: loc,
            initialValue: settings.terminalFontSize,
            onSelected: controller.setTerminalFontSize,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _SettingsTile(
          icon: Icons.text_fields_outlined,
          title: loc.settingsCursorStyle,
          trailing: SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'block', label: Text(loc.cursorStyleBlock)),
              ButtonSegment(
                value: 'underline',
                label: Text(loc.cursorStyleUnderline),
              ),
              ButtonSegment(value: 'bar', label: Text(loc.cursorStyleBar)),
            ],
            selected: {settings.terminalCursorStyle},
            onSelectionChanged: (value) {
              controller.setTerminalCursorStyle(value.first);
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _SettingsTile(
          icon: Icons.sync_problem_outlined,
          title: loc.settingsReconnectAttempts,
          subtitle: _reconnectAttemptsLabel(
            loc,
            settings.terminalReconnectMaxAttempts,
          ),
          onTap: () => _showReconnectAttemptsPicker(
            context,
            loc: loc,
            initialValue: settings.terminalReconnectMaxAttempts,
            onSelected: controller.setTerminalReconnectMaxAttempts,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _SettingsTile(
          icon: Icons.schedule_outlined,
          title: loc.settingsReconnectDelay,
          subtitle:
              '${settings.terminalReconnectBaseDelaySeconds} ${loc.settingsReconnectDelayUnitSeconds}',
          onTap: () => _showReconnectDelayPicker(
            context,
            loc: loc,
            initialValue: settings.terminalReconnectBaseDelaySeconds,
            onSelected: controller.setTerminalReconnectBaseDelaySeconds,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _SectionHeader(title: loc.sectionSecurity),
        const SizedBox(height: AppSpacing.sm),
        _SettingsTile(
          icon: Icons.fingerprint_outlined,
          title: loc.settingsBiometricLock,
          subtitle: loc.settingsBiometricLockSubtitle,
          trailing: Switch.adaptive(
            value: false,
            onChanged: (_) => _showComingSoon(context),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _SectionHeader(title: loc.sectionAbout),
        const SizedBox(height: AppSpacing.sm),
        _SettingsTile(
          icon: Icons.info_outline,
          title: loc.settingsVersion,
          subtitle: '1.0.0',
        ),
      ],
    );
  }
}

class _SecondaryScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SecondaryScaffold({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Container(
        color: theme.colorScheme.surfaceContainerLowest,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxxl,
            ),
            children: children,
          ),
        ),
      ),
    );
  }
}

class _SimpleEntry extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const _SimpleEntry({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.mdAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdAll,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(icon, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.primary,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null && trailing is! SegmentedButton)
                    trailing!,
                  if (trailing == null && onTap != null)
                    Icon(
                      Icons.chevron_right,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
              if (trailing is SegmentedButton) ...[
                const SizedBox(height: AppSpacing.md),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _terminalThemeLabel({
  required AppLocalizations loc,
  required String themeId,
  required Brightness appBrightness,
}) {
  if (themeId == 'system') return loc.terminalThemeFollowSystem;
  return AppTerminalTheme.resolve(themeId, appBrightness).name;
}

Future<void> _showTerminalThemePicker(
  BuildContext context, {
  required AppLocalizations loc,
  required String currentThemeId,
  required ValueChanged<String> onSelected,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final appBrightness = Theme.of(context).brightness;
      final options = <(String, String)>[
        ('system', loc.terminalThemeFollowSystem),
        ...AppTerminalTheme.presets.map((t) => (t.id, t.name)),
      ];

      return SafeArea(
        child: ListView(
          children: [
            ListTile(
              title: Text(
                loc.settingsTerminalTheme,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            for (final option in options)
              ListTile(
                title: Text(option.$2),
                subtitle: option.$1 == 'system'
                    ? Text(
                        AppTerminalTheme.resolve(option.$1, appBrightness).name,
                      )
                    : null,
                trailing: option.$1 == currentThemeId
                    ? Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  onSelected(option.$1);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      );
    },
  );
}

Future<void> _showTerminalFontSizePicker(
  BuildContext context, {
  required AppLocalizations loc,
  required double initialValue,
  required ValueChanged<double> onSelected,
}) async {
  var value = initialValue;

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.settingsFontSize,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(value.toStringAsFixed(0)),
                  Slider(
                    min: 10,
                    max: 24,
                    divisions: 14,
                    value: value,
                    label: value.toStringAsFixed(0),
                    onChanged: (next) => setState(() => value = next),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        onSelected(value);
                        Navigator.of(context).pop();
                      },
                      child: Text(loc.save),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

String _reconnectAttemptsLabel(AppLocalizations loc, int attempts) {
  if (attempts <= 0) return loc.settingsReconnectDisabled;
  return attempts.toString();
}

Future<void> _showReconnectAttemptsPicker(
  BuildContext context, {
  required AppLocalizations loc,
  required int initialValue,
  required ValueChanged<int> onSelected,
}) async {
  var value = initialValue.clamp(0, 10);

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.settingsReconnectAttempts,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(_reconnectAttemptsLabel(loc, value)),
                  Slider(
                    min: 0,
                    max: 10,
                    divisions: 10,
                    value: value.toDouble(),
                    label: _reconnectAttemptsLabel(loc, value),
                    onChanged: (next) => setState(() => value = next.round()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        onSelected(value);
                        Navigator.of(context).pop();
                      },
                      child: Text(loc.save),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> _showReconnectDelayPicker(
  BuildContext context, {
  required AppLocalizations loc,
  required int initialValue,
  required ValueChanged<int> onSelected,
}) async {
  var value = initialValue.clamp(1, 10);

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.settingsReconnectDelay,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('$value ${loc.settingsReconnectDelayUnitSeconds}'),
                  Slider(
                    min: 1,
                    max: 10,
                    divisions: 9,
                    value: value.toDouble(),
                    label: '$value ${loc.settingsReconnectDelayUnitSeconds}',
                    onChanged: (next) => setState(() => value = next.round()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        onSelected(value);
                        Navigator.of(context).pop();
                      },
                      child: Text(loc.save),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

void _showComingSoon(BuildContext context) {
  final loc = AppLocalizations.of(context)!;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(loc.profileComingSoon)));
}
