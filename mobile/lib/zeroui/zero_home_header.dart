import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/models/server_info/server_info.model.dart';
import 'package:immich_mobile/providers/auth.provider.dart';
import 'package:immich_mobile/providers/server_info.provider.dart';
import 'package:immich_mobile/zeroui/pages/zero_theme_page.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';

Future<AndroidDeviceInfo>? _androidInfoFuture;

Future<AndroidDeviceInfo> _androidInfo() => _androidInfoFuture ??= DeviceInfoPlugin().androidInfo;

class ZeroHomeHeader extends ConsumerWidget {
  const ZeroHomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.zeroT;
    final settings = context.zero;
    final cards = settings.homeLayout().order;
    if (cards.isEmpty) {
      return const SizedBox.shrink();
    }
    final colors = ZeroColors.of(context);
    final auth = ref.watch(authProvider);
    final serverInfo = ref.watch(serverInfoProvider);
    final connected = auth.isAuthenticated &&
        serverInfo.versionStatus != VersionStatus.error &&
        serverInfo.serverVersion.major > 0;
    final statusTitle = connected
        ? t('home_status_working')
        : (auth.isAuthenticated ? t('home_status_detecting') : t('home_status_idle'));
    final statusSummary = connected
        ? t('home_status_working_sub')
        : (auth.isAuthenticated ? t('home_status_detecting_sub') : t('home_status_idle_sub'));

    Widget buildCard(ZeroHomeCard card) {
      return switch (card) {
        ZeroHomeCard.status => ZeroCard(
          color: connected
              ? (settings.monet
                    ? Theme.of(context).colorScheme.secondaryContainer
                    : (context.zeroIsDark ? const Color(0xFF1A3825) : const Color(0xFFDFFAE4)))
              : colors.accentContainer,
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: 152,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 100, 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        statusTitle,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: colors.content),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        statusSummary,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          color: colors.content.withValues(alpha: 0.68),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: -38,
                  bottom: -45,
                  child: ZeroCheckRing(
                    size: 170,
                    color: connected
                        ? (settings.monet ? colors.accent.withValues(alpha: 0.8) : const Color(0xFF36D167))
                        : (auth.isAuthenticated ? colors.muted : colors.danger),
                    showCheck: connected,
                    showCross: !auth.isAuthenticated,
                  ),
                ),
              ],
            ),
          ),
        ),
        ZeroHomeCard.device => ZeroCard(
          padding: EdgeInsets.zero,
          child: FutureBuilder<AndroidDeviceInfo>(
            future: Platform.isAndroid ? _androidInfo() : null,
            builder: (context, snapshot) {
              final info = snapshot.data;
              final summary = info == null
                  ? (snapshot.hasError || !Platform.isAndroid ? t('zero_unavailable') : t('home_device_loading'))
                  : '${info.model} · Android ${info.version.release} · API ${info.version.sdkInt}';
              return ZeroListRow(
                title: t('zero_home_card_device'),
                summary: summary,
                icon: const ZeroIconSpec(Icons.smartphone_rounded, line: Icons.smartphone_outlined, hueIndex: 0),
              );
            },
          ),
        ),
        ZeroHomeCard.server => ZeroCard(
          padding: EdgeInsets.zero,
          child: ZeroListRow(
            title: t('zero_home_card_server'),
            summary: connected
                ? 'v${serverInfo.serverVersion.major}.${serverInfo.serverVersion.minor}.${serverInfo.serverVersion.patch}'
                : t('zero_server_not_set'),
            icon: const ZeroIconSpec(Icons.dns_rounded, line: Icons.dns_outlined, hueIndex: 4),
          ),
        ),
        ZeroHomeCard.appearance => ZeroCard(
          padding: EdgeInsets.zero,
          child: ZeroArrowRow(
            title: t('zero_home_card_appearance'),
            summary: t('zero_home_card_appearance_sub'),
            icon: const ZeroIconSpec(Icons.palette_rounded, line: Icons.palette_outlined, hueIndex: 2),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ZeroThemePage()),
            ),
          ),
        ),
      };
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final card in cards) buildCard(card)],
      ),
    );
  }
}
