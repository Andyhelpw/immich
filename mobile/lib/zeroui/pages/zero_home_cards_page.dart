import 'package:flutter/material.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';

const Map<ZeroHomeCard, ZeroIconSpec> _cardIcons = {
  ZeroHomeCard.status: ZeroIconSpec(Icons.check_circle_rounded, line: Icons.check_circle_outline_rounded, hueIndex: 7),
  ZeroHomeCard.device: ZeroIconSpec(Icons.smartphone_rounded, line: Icons.smartphone_outlined, hueIndex: 0),
  ZeroHomeCard.server: ZeroIconSpec(Icons.dns_rounded, line: Icons.dns_outlined, hueIndex: 4),
  ZeroHomeCard.appearance: ZeroIconSpec(Icons.palette_rounded, line: Icons.palette_outlined, hueIndex: 2),
};

class ZeroHomeCardsPage extends StatelessWidget {
  const ZeroHomeCardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.zeroT;
    final controller = context.zeroController;
    final settings = controller.settings;
    final layout = settings.homeLayout();
    final order = [...layout.order];
    final hidden = [...layout.hidden];
    final colors = ZeroColors.of(context);
    final titles = <ZeroHomeCard, String>{
      ZeroHomeCard.status: t('zero_home_card_status'),
      ZeroHomeCard.device: t('zero_home_card_device'),
      ZeroHomeCard.server: t('zero_home_card_server'),
      ZeroHomeCard.appearance: t('zero_home_card_appearance'),
    };
    final summaries = <ZeroHomeCard, String>{
      ZeroHomeCard.status: t('zero_home_card_status_sub'),
      ZeroHomeCard.device: t('zero_home_card_device_sub'),
      ZeroHomeCard.server: t('zero_home_card_server_sub'),
      ZeroHomeCard.appearance: t('zero_home_card_appearance_sub'),
    };

    void persist() {
      controller.update(
        (current) => current.copyWith(
          homeOrder: order.map((card) => card.id).join(','),
          homeHidden: hidden.map((card) => card.id).join(','),
        ),
      );
    }

    void move(int index, int delta) {
      final target = index + delta;
      if (target < 0 || target >= order.length) {
        return;
      }
      final card = order.removeAt(index);
      order.insert(target, card);
      persist();
    }

    return ZeroPageScaffold(
      title: t('home_edit_title'),
      children: [
        ZeroSectionTitle(t('home_card_on_home')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < order.length; i++)
                ZeroListRow(
                  title: titles[order[i]] ?? order[i].id,
                  summary: summaries[order[i]],
                  icon: _cardIcons[order[i]],
                  endActions: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: i > 0
                            ? () {
                                zeroHaptic(context);
                                move(i, -1);
                              }
                            : null,
                        tooltip: t('move_up'),
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.keyboard_arrow_up_rounded,
                          size: 22,
                          color: i > 0 ? colors.muted : colors.muted.withValues(alpha: 0.25),
                        ),
                      ),
                      IconButton(
                        onPressed: i < order.length - 1
                            ? () {
                                zeroHaptic(context);
                                move(i, 1);
                              }
                            : null,
                        tooltip: t('move_down'),
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 22,
                          color: i < order.length - 1 ? colors.muted : colors.muted.withValues(alpha: 0.25),
                        ),
                      ),
                      const SizedBox(width: 4),
                      ZeroSwitch(
                        value: true,
                        onChanged: (_) {
                          final card = order.removeAt(i);
                          if (!hidden.contains(card)) {
                            hidden.add(card);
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
          ZeroSectionTitle(t('home_edit_closed_title')),
          ZeroCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final card in hidden)
                  ZeroListRow(
                    title: titles[card] ?? card.id,
                    summary: summaries[card],
                    icon: _cardIcons[card],
                    endActions: ZeroSwitch(
                      value: false,
                      onChanged: (value) {
                        if (!value) {
                          return;
                        }
                        hidden.remove(card);
                        if (!order.contains(card)) {
                          order.add(card);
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
            t('home_edit_hint'),
            style: TextStyle(fontSize: 13, height: 1.5, color: colors.muted),
          ),
        ),
      ],
    );
  }
}
