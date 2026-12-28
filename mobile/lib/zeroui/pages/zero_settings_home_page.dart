import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:immich_mobile/zeroui/pages/zero_theme_page.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';
import 'package:immich_mobile/zeroui/zero_controller.dart';
import 'package:immich_mobile/zeroui/zero_launcher.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';
import 'package:immich_mobile/services/localization.service.dart';
import 'package:immich_mobile/zeroui/zero_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ZeroSettingsHomePage extends StatefulWidget {
  const ZeroSettingsHomePage({super.key});

  @override
  State<ZeroSettingsHomePage> createState() => _ZeroSettingsHomePageState();
}

class _ZeroSettingsHomePageState extends State<ZeroSettingsHomePage> {
  bool _checkingUpdate = false;
  bool _launcherVisible = true;

  @override
  void initState() {
    super.initState();
    zeroLauncherVisible().then((visible) {
      if (mounted) {
        setState(() => _launcherVisible = visible);
      }
    });
  }

  Future<void> _setLauncherVisible(bool visible) async {
    if (!visible) {
      final t = context.zeroT;
      final confirmed = await showZeroConfirmDialog(
        context,
        title: t('hide_launcher_icon'),
        message: t('hide_launcher_icon_confirm_msg'),
        confirmLabel: t('hide_launcher_icon_do'),
        cancelLabel: t('cancel'),
        destructive: true,
      );
      if (!confirmed) {
        return;
      }
    }
    await zeroSetLauncherVisible(visible);
    if (mounted) {
      setState(() => _launcherVisible = visible);
    }
  }

  Future<void> _checkUpdates() async {
    if (_checkingUpdate) {
      return;
    }
    final t = context.zeroT;
    setState(() => _checkingUpdate = true);
    final result = await zeroCheckForUpdates();
    if (!mounted) {
      return;
    }
    setState(() => _checkingUpdate = false);
    context.zeroController.update((current) => current.copyWith(lastUpdateCheck: DateTime.now().millisecondsSinceEpoch));
    if (result.failed) {
      _toast(t('update_check_failed'));
      return;
    }
    if (!result.available) {
      _toast(t('update_up_to_date'));
      return;
    }
    await showZeroPanel<void>(
      context,
      title: t('update_available'),
      builder: (panelContext) {
        final colors = ZeroColors.of(panelContext);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              result.latestVersion,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: colors.content),
            ),
            if (result.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: SingleChildScrollView(
                  child: SelectableText(
                    result.notes,
                    style: TextStyle(fontSize: 13, height: 1.45, color: colors.muted),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ZeroButton(
                  label: t('cancel'),
                  filled: false,
                  onTap: () => Navigator.of(panelContext).pop(),
                ),
                const SizedBox(width: 8),
                ZeroButton(
                  label: t('update_action'),
                  onTap: () {
                    Navigator.of(panelContext).pop();
                    _openUrl(result.url);
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openUrl(String url) {
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zeroT;
    final controller = context.zeroController;
    final settings = controller.settings;
    final colors = ZeroColors.of(context);
    const themeIcon = ZeroIconSpec(Icons.palette_rounded, line: Icons.palette_outlined, hueIndex: 2);
    const languageIcon = ZeroIconSpec(Icons.translate_rounded, line: Icons.translate_outlined, hueIndex: 0);
    const logIcon = ZeroIconSpec(Icons.bug_report_rounded, line: Icons.bug_report_outlined, hueIndex: 5);
    const updateIcon = ZeroIconSpec(Icons.system_update_rounded, line: Icons.system_update_outlined, hueIndex: 4);
    const checkIcon = ZeroIconSpec(Icons.refresh_rounded, line: Icons.refresh_outlined, hueIndex: 8);
    const aboutIcon = ZeroIconSpec(Icons.info_rounded, line: Icons.info_outlined, hueIndex: 1);
    const githubIcon = ZeroIconSpec(Icons.code_rounded, line: Icons.code_outlined, hueIndex: 9);

    return ZeroPageScaffold(
      title: t('zero_app_settings_title'),
      children: [
        ZeroSectionTitle(t('appearance')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: ZeroArrowRow(
            title: t('theme_settings'),
            summary: t('theme_settings_sub'),
            icon: themeIcon,
            onTap: () => _push(const ZeroThemePage()),
          ),
        ),
        ZeroSectionTitle(t('language')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: ZeroOptionRow<int>(
            title: t('language'),
            summary: t('language_sub'),
            icon: languageIcon,
            values: const [0, 1, 2, 3],
            selected: settings.language,
            labelOf: (value) => switch (value) {
              1 => t('lang_zh'),
              2 => t('lang_en'),
              3 => t('lang_ru'),
              _ => t('zero_language_system'),
            },
            onChanged: (value) {
              controller.update((current) => current.copyWith(language: value));
              unawaited(_applyZeroLanguage(context, value));
            },
          ),
        ),
        ZeroSectionTitle(t('log_section')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: ZeroArrowRow(
            title: t('app_log'),
            summary: t('app_log_sub'),
            icon: logIcon,
            onTap: () => _push(const ZeroCrashLogPage()),
          ),
        ),
        ZeroSectionTitle(t('update_section')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ZeroSwitchRow(
                title: t('auto_check_update'),
                summary: t('auto_check_update_sub'),
                icon: updateIcon,
                value: settings.autoCheckUpdate,
                onChanged: (value) => controller.update((current) => current.copyWith(autoCheckUpdate: value)),
              ),
              ZeroArrowRow(
                title: t('check_update'),
                summary: _checkingUpdate ? t('update_checking') : t('check_update_sub'),
                icon: checkIcon,
                onTap: _checkingUpdate ? null : _checkUpdates,
                enabled: !_checkingUpdate,
              ),
            ],
          ),
        ),
        ZeroSectionTitle(t('privacy_section')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: ZeroSwitchRow(
            title: t('hide_launcher_icon'),
            summary: t('zero_hide_launcher_sub'),
            icon: const ZeroIconSpec(Icons.visibility_off_rounded, line: Icons.visibility_off_outlined, hueIndex: 9),
            value: !_launcherVisible,
            onChanged: (hide) => _setLauncherVisible(!hide),
          ),
        ),
        ZeroSectionTitle(t('others')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ZeroArrowRow(
                title: t('about'),
                summary: t('about_sub'),
                icon: aboutIcon,
                onTap: () => _push(const ZeroAboutPage()),
              ),
              ZeroArrowRow(
                title: t('github_repo'),
                summary: t('github_repo_sub'),
                icon: githubIcon,
                onTap: () => _openUrl('https://github.com/$kZeroUpdateRepo'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(26, 14, 26, 16),
          child: Text(
            t('theme_settings_sub'),
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ),
      ],
    );
  }
}

class ZeroAboutPage extends StatefulWidget {
  const ZeroAboutPage({super.key});

  @override
  State<ZeroAboutPage> createState() => _ZeroAboutPageState();
}

class _ZeroAboutPageState extends State<ZeroAboutPage> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() => _version = '${info.version}+${info.buildNumber}');
      }
    });
  }

  void _openUrl(String url) {
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zeroT;
    final colors = ZeroColors.of(context);
    return ZeroPageScaffold(
      title: t('about'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.photo_library_rounded, color: colors.onAccent, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Immich', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      '${t('zero_version')} $_version',
                      style: TextStyle(fontSize: 13, color: colors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ZeroArrowRow(
                title: t('zero_about_zeroui'),
                summary: t('zero_about_zeroui_sub'),
                icon: const ZeroIconSpec(Icons.auto_awesome_rounded, line: Icons.auto_awesome_outlined, hueIndex: 0),
                onTap: () => _openUrl('https://github.com/Nagikun0/ZeroUI'),
              ),
              ZeroArrowRow(
                title: t('zero_about_immich'),
                summary: t('zero_about_immich_sub'),
                icon: const ZeroIconSpec(Icons.photo_library_rounded, line: Icons.photo_library_outlined, hueIndex: 2),
                onTap: () => _openUrl('https://github.com/immich-app/immich'),
              ),
              ZeroArrowRow(
                title: t('contributors_title'),
                summary: t('contributors_sub'),
                icon: const ZeroIconSpec(Icons.people_rounded, line: Icons.people_outlined, hueIndex: 7),
                onTap: () => _openUrl('https://github.com/immich-app/immich/graphs/contributors'),
              ),
              ZeroArrowRow(
                title: t('open_source_licenses'),
                summary: t('about_sub'),
                icon: const ZeroIconSpec(Icons.description_rounded, line: Icons.description_outlined, hueIndex: 4),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Immich',
                  applicationVersion: _version,
                  applicationLegalese: 'Interface based on ZeroUI',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ZeroCrashLogPage extends StatefulWidget {
  const ZeroCrashLogPage({super.key});

  @override
  State<ZeroCrashLogPage> createState() => _ZeroCrashLogPageState();
}

class _ZeroCrashLogPageState extends State<ZeroCrashLogPage> {
  String? _log;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final text = await ZeroUiController.instance.readCrashLog();
    if (mounted) {
      setState(() => _log = text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zeroT;
    final colors = ZeroColors.of(context);
    final log = _log ?? '';
    return ZeroPageScaffold(
      title: t('app_log'),
      trailing: IconButton(
        tooltip: t('zero_clear_log'),
        icon: Icon(Icons.delete_outlined, color: colors.content),
        onPressed: () async {
          final confirmed = await showZeroConfirmDialog(
            context,
            title: t('zero_clear_log'),
            message: t('zero_clear_log_confirm'),
            confirmLabel: t('zero_clear_log'),
            cancelLabel: t('cancel'),
            destructive: true,
          );
          if (confirmed) {
            await ZeroUiController.instance.clearCrashLog();
            await _reload();
          }
        },
      ),
      children: [
        ZeroCard(
          child: log.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(t('zero_app_log_empty'), style: TextStyle(fontSize: 14, color: colors.muted)),
                  ),
                )
              : SelectableText(
                  log,
                  style: TextStyle(fontSize: 12.5, height: 1.45, color: colors.content),
                ),
        ),
      ],
    );
  }
}

Future<void> _applyZeroLanguage(BuildContext context, int value) async {
  final systemLanguage = PlatformDispatcher.instance.locale.languageCode;
  final Locale locale;
  switch (value) {
    case 1:
      locale = const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
      break;
    case 2:
      locale = const Locale('en');
      break;
    case 3:
      locale = const Locale('ru');
      break;
    default:
      locale = switch (systemLanguage) {
        'zh' => const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
        'ru' => const Locale('ru'),
        _ => const Locale('en'),
      };
      break;
  }
  try {
    await context.setLocale(locale);
    await loadTranslations();
  } catch (_) {}
}
