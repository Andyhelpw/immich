import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/constants/constants.dart';
import 'package:immich_mobile/domain/models/events.model.dart';
import 'package:immich_mobile/domain/utils/event_stream.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/generated/translations.g.dart';
import 'package:immich_mobile/presentation/pages/search/paginated_search.provider.dart';
import 'package:immich_mobile/providers/infrastructure/album.provider.dart';
import 'package:immich_mobile/providers/infrastructure/memory.provider.dart';
import 'package:immich_mobile/providers/infrastructure/readonly_mode.provider.dart';
import 'package:immich_mobile/providers/search/search_input_focus.provider.dart';
import 'package:immich_mobile/providers/tab.provider.dart';
import 'package:immich_mobile/routing/router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:immich_mobile/zeroui/zero_background.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';
import 'package:immich_mobile/zeroui/zero_controller.dart';
import 'package:immich_mobile/zeroui/zero_nav_bar.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';
import 'package:immich_mobile/zeroui/zero_update.dart';

@RoutePage()
class TabShellPage extends ConsumerStatefulWidget {
  const TabShellPage({super.key});

  @override
  ConsumerState<TabShellPage> createState() => _TabShellPageState();
}

class _TabShellPageState extends ConsumerState<TabShellPage> {
  static const _routeTabs = [
    ZeroNavTab.timeline,
    ZeroNavTab.search,
    ZeroNavTab.albums,
    ZeroNavTab.library,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoCheckForUpdate());
  }

  Future<void> _autoCheckForUpdate() async {
    final settings = ZeroUiController.instance.settings;
    if (!settings.autoCheckUpdate) {
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - settings.lastUpdateCheck < const Duration(hours: 6).inMilliseconds) {
      return;
    }
    final result = await zeroCheckForUpdates();
    if (!mounted) {
      return;
    }
    ZeroUiController.instance.update(
      (current) => current.copyWith(lastUpdateCheck: DateTime.now().millisecondsSinceEpoch),
    );
    if (result.failed || !result.available) {
      return;
    }
    final t = context.zeroT;
    final open = await showZeroPanel<bool>(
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
                constraints: const BoxConstraints(maxHeight: 220),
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
                ZeroButton(label: t('cancel'), filled: false, onTap: () => Navigator.of(panelContext).pop(false)),
                const SizedBox(width: 8),
                ZeroButton(label: t('update_action'), onTap: () => Navigator.of(panelContext).pop(true)),
              ],
            ),
          ],
        );
      },
    );
    if (open == true) {
      launchUrl(Uri.parse(result.url), mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReadonlyModeEnabled = ref.watch(readonlyModeProvider);
    final settings = context.zero;
    final extras = settings.extras;
    final visibleTabs = settings.navLayout().order;
    final labels = <ZeroNavTab, String>{
      ZeroNavTab.timeline: context.t.photos,
      ZeroNavTab.search: context.t.search,
      ZeroNavTab.albums: context.t.albums,
      ZeroNavTab.library: context.t.library$,
    };
    final icons = <ZeroNavTab, (IconData, IconData)>{
      ZeroNavTab.timeline: (Icons.photo_library_outlined, Icons.photo_library),
      ZeroNavTab.search: (Icons.search_rounded, Icons.search),
      ZeroNavTab.albums: (Icons.photo_album_outlined, Icons.photo_album_rounded),
      ZeroNavTab.library: (Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
    };
    final navItems = [
      for (final tab in visibleTabs)
        ZeroNavBarItem(
          label: labels[tab] ?? tab.defaultLabel,
          icon: icons[tab]!.$1,
          selectedIcon: icons[tab]!.$2,
          enabled: tab == ZeroNavTab.timeline || !isReadonlyModeEnabled,
        ),
    ];

    return AutoTabsRouter(
      routes: const [MainTimelineRoute(), SearchRoute(), AlbumsRoute(), LibraryRoute()],
      duration: context.zeroReducedMotion ? Duration.zero : const Duration(milliseconds: 300),
      transitionBuilder: (context, child, animation) => FadeTransition(opacity: animation, child: child),
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);
        var selectedIndex = visibleTabs.indexWhere((tab) => _routeTabs.indexOf(tab) == tabsRouter.activeIndex);
        if (selectedIndex < 0) {
          selectedIndex = 0;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (tabsRouter.activeIndex != kPhotoTabIndex) {
              tabsRouter.setActiveIndex(kPhotoTabIndex);
            }
          });
        }

        void onSelected(int visibleIndex) {
          final routeIndex = _routeTabs.indexOf(visibleTabs[visibleIndex]);
          _onNavigationSelected(tabsRouter, routeIndex, ref);
        }

        final wideLayout = MediaQuery.sizeOf(context).width >= 600 && extras.wideNav == ZeroWideNav.rail;
        final miuix = context.zeroMiuix;
        final homeBackground = settings.hasBackground && extras.bgScope == ZeroBackgroundScope.home;
        final bottomBar = wideLayout
            ? null
            : _BottomNavigationBar(items: navItems, selectedIndex: selectedIndex, onSelected: onSelected);
        final media = MediaQuery.of(context);
        final scaffold = Scaffold(
          backgroundColor: homeBackground ? Colors.transparent : null,
          resizeToAvoidBottomInset: false,
          body: wideLayout
              ? Row(
                  children: [
                    ZeroNavigationRailView(items: navItems, selectedIndex: selectedIndex, onSelected: onSelected),
                    Expanded(child: child),
                  ],
                )
              : miuix
              ? Stack(
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: MediaQuery(
                          data: media.copyWith(
                            padding: media.padding.copyWith(bottom: media.padding.bottom + 88),
                          ),
                          child: child,
                        ),
                      ),
                    ),
                    if (bottomBar != null) Positioned(left: 0, right: 0, bottom: 0, child: bottomBar),
                  ],
                )
              : child,
          bottomNavigationBar: miuix ? null : bottomBar,
        );
        return PopScope(
          canPop: tabsRouter.activeIndex == kPhotoTabIndex,
          onPopInvokedWithResult: (didPop, _) => !didPop ? tabsRouter.setActiveIndex(kPhotoTabIndex) : null,
          child: homeBackground
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    ZeroBackgroundImage(settings: settings, filePath: settings.homeBackground),
                    scaffold,
                  ],
                )
              : scaffold,
        );
      },
    );
  }
}

void _onNavigationSelected(TabsRouter router, int index, WidgetRef ref) {
  // On Photos page menu tapped
  if (router.activeIndex == kPhotoTabIndex && index == kPhotoTabIndex) {
    EventStream.shared.emit(const ScrollToTopEvent());
  }

  if (index == kPhotoTabIndex) {
    ref.invalidate(memoryLaneProvider);
  }

  if (router.activeIndex != kSearchTabIndex && index == kSearchTabIndex) {
    ref.read(searchPreFilterProvider.notifier).clear();
  }

  // On Search page tapped
  if (router.activeIndex == kSearchTabIndex && index == kSearchTabIndex) {
    ref.read(searchInputFocusProvider).requestFocus();
  }

  // Album page
  if (index == kAlbumTabIndex) {
    unawaited(ref.read(remoteAlbumProvider.notifier).refresh());
  }

  router.setActiveIndex(index);
  ref.read(tabProvider.notifier).state = TabEnum.values[index];
}

class _BottomNavigationBar extends ConsumerStatefulWidget {
  const _BottomNavigationBar({required this.items, required this.selectedIndex, required this.onSelected});

  final List<ZeroNavBarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  ConsumerState createState() => _BottomNavigationBarState();
}

class _BottomNavigationBarState extends ConsumerState<_BottomNavigationBar> {
  bool hideNavigationBar = false;
  StreamSubscription? _eventSubscription;

  @override
  void initState() {
    super.initState();
    _eventSubscription = EventStream.shared.listen<MultiSelectToggleEvent>(_onEvent);
  }

  void _onEvent(MultiSelectToggleEvent event) {
    setState(() {
      hideNavigationBar = event.isEnabled;
    });
  }

  @override
  void dispose() {
    unawaited(_eventSubscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (hideNavigationBar) {
      return const SizedBox.shrink();
    }

    return ZeroBottomNavigationBar(items: widget.items, selectedIndex: widget.selectedIndex, onSelected: widget.onSelected);
  }
}
