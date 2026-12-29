import 'package:flutter/material.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/generated/translations.g.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';

class FilterBottomSheetScaffold extends StatelessWidget {
  const FilterBottomSheetScaffold({
    super.key,
    required this.child,
    this.onSearch,
    required this.onClear,
    required this.title,
    this.expanded,
  });

  final bool? expanded;
  final String title;
  final Widget child;
  final Function()? onSearch;
  final Function() onClear;

  @override
  Widget build(BuildContext context) {
    Widget buildChildWidget() {
      if (expanded != null && expanded == true) {
        return Expanded(child: child);
      }
      return child;
    }

    final colors = ZeroColors.of(context);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Text(
              title,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: colors.content),
            ),
          ),
          if (expanded == true)
            Expanded(child: ZeroSettingsTheme(child: child))
          else
            ZeroSettingsTheme(child: buildChildWidget()),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: ZeroButton(
                    label: context.t.clear,
                    filled: false,
                    onTap: () {
                      onClear();
                      context.pop();
                    },
                  ),
                ),
                if (onSearch != null) const SizedBox(width: 12),
                if (onSearch != null)
                  Expanded(
                    child: ZeroButton(
                      key: const Key('search_filter_apply'),
                      label: context.t.search_filter_apply,
                      onTap: () {
                        onSearch!();
                        context.pop();
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
