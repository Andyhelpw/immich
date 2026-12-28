import 'package:flutter/material.dart';
import 'package:immich_mobile/generated/translations.g.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';

const Map<ZeroNavTab, ZeroIconSpec> _tabIcons = {
  ZeroNavTab.timeline: ZeroIconSpec(Icons.photo_library_rounded, line: Icons.photo_library_outlined, hueIndex: 0),
  ZeroNavTab.search: ZeroIconSpec(Icons.search_rounded, line: Icons.search_outlined, hueIndex: 4),
  ZeroNavTab.albums: ZeroIconSpec(Icons.photo_album_rounded, line: Icons.photo_album_outlined, hueIndex: 7),
  ZeroNavTab.library: ZeroIconSpec(Icons.space_dashboard_rounded, line: Icons.space_dashboard_outlined, hueIndex: 8),
};

class ZeroNavTabsPage extends StatelessWidget {
  const ZeroNavTabsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.zeroT;
    final controller = context.zeroController;
    final settings = controller.settings;
    final layout = settings.navLayout();
    final order = [...layout.order];
    final hidden = [...layout.hidden];
    final colors = ZeroColors.of(context);
    final labels = <ZeroNavTab, String>{
      ZeroNavTab.timeline: context.t.photos,
      ZeroNavTab.search: context.t.search,
      ZeroNavTab.albums: context.t.albums,
      ZeroNavTab.library: context.t.library$,
    };

    void persist() {
      controller.update(
        (current) => current.copyWith(
          navOrder: order.map((tab) => tab.name).join(','),
          navHidden: hidden.map((tab) => tab.name).join(','),
        ),
      );
    }

    void move(int index, int delta) {
      final target = index + delta;
      if (target < 0 || target >= order.length) {
        return;
      }
      final tab = order.removeAt(index);
      order.insert(target, tab);
      persist();
    }

    return ZeroPageScaffold(
      title: t('nav_tabs_title'),
      children: [
        ZeroSectionTitle(t('nav_tabs_shown')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < order.length; i++)
                ZeroListRow(
                  title: labels[order[i]] ?? order[i].name,
                  summary: order[i].removable ? null : t('nav_tabs_fixed'),
                  icon: _tabIcons[order[i]],
                  endActions: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _OrderButton(
                        icon: Icons.keyboard_arrow_up_rounded,
                        tooltip: t('move_up'),
                        onTap: i > 0 ? () => move(i, -1) : null,
                      ),
                      _OrderButton(
                        icon: Icons.keyboard_arrow_down_rounded,
                        tooltip: t('move_down'),
                        onTap: i < order.length - 1 ? () => move(i, 1) : null,
                      ),
                      const SizedBox(width: 4),
                      ZeroSwitch(
                        value: true,
                        enabled: order[i].removable,
                        onChanged: (value) {
                          if (value || !order[i].removable) {
                            return;
                          }
                          final tab = order.removeAt(i);
                          if (!hidden.contains(tab)) {
                            hidden.add(tab);
                          }
                          persist();
                        },
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (hidden.isNotEmpty) ...[
          ZeroSectionTitle(t('nav_tabs_closed')),
          ZeroCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final tab in hidden)
                  ZeroListRow(
                    title: labels[tab] ?? tab.name,
                    icon: _tabIcons[tab],
                    endActions: ZeroSwitch(
                      value: false,
                      onChanged: (value) {
                        if (!value) {
                          return;
                        }
                        hidden.remove(tab);
                        if (!order.contains(tab)) {
                          order.add(tab);
                        }
                        persist();
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(26, 14, 26, 16),
          child: Text(
            t('nav_tabs_hint'),
            style: TextStyle(fontSize: 13, height: 1.5, color: colors.muted),
          ),
        ),
      ],
    );
  }
}

class _OrderButton extends StatelessWidget {
  const _OrderButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    return IconButton(
      onPressed: onTap == null
          ? null
          : () {
              zeroHaptic(context);
              onTap!();
            },
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
      padding: EdgeInsets.zero,
      icon: Icon(
        icon,
        size: 22,
        color: onTap == null ? colors.muted.withValues(alpha: 0.25) : colors.muted,
      ),
    );
  }
}
