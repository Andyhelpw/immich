import 'dart:convert';

enum ZeroUiStyle {
  miuix('ui_style_miuix'),
  material('ui_style_material');

  const ZeroUiStyle(this.labelKey);
  final String labelKey;
}

enum ZeroPaletteStyle {
  tonalSpot('monet_style_tonal_spot'),
  neutral('monet_style_neutral'),
  vibrant('monet_style_vibrant'),
  expressive('monet_style_expressive'),
  rainbow('monet_style_rainbow'),
  fruitSalad('monet_style_fruit_salad'),
  monochrome('monet_style_monochrome'),
  fidelity('monet_style_fidelity'),
  content('monet_style_content'),
  cmf('monet_style_cmf');

  const ZeroPaletteStyle(this.labelKey);
  final String labelKey;

  bool get supportsSpec2025 => this == tonalSpot || this == neutral || this == vibrant || this == expressive;
}

enum ZeroColorSpec {
  auto('follow_system'),
  spec2021('color_spec_2021'),
  spec2025('color_spec_2025');

  const ZeroColorSpec(this.labelKey);
  final String labelKey;

  int resolve(ZeroPaletteStyle style, {required bool systemSupports2025}) {
    if (style == ZeroPaletteStyle.cmf) {
      return 2026;
    }
    if (!style.supportsSpec2025) {
      return 2021;
    }
    if (this == spec2025) {
      return 2025;
    }
    if (this == auto && systemSupports2025) {
      return 2025;
    }
    return 2021;
  }
}

enum ZeroMotionMode {
  system('follow_system'),
  reduced('reduce_motion_on'),
  full('reduce_motion_off');

  const ZeroMotionMode(this.labelKey);
  final String labelKey;
}

enum ZeroGlassMode {
  off('glass_off'),
  frosted('glass_frosted'),
  liquid('glass_liquid'),
  hyper('glass_hyper');

  const ZeroGlassMode(this.labelKey);
  final String labelKey;
}

enum ZeroCardMaterial {
  solid('home_bg_cards_solid'),
  blur('glass_frosted'),
  liquid('glass_liquid'),
  hyper('glass_hyper');

  const ZeroCardMaterial(this.labelKey);
  final String labelKey;
}


ZeroGlassMode zeroEffectiveGlassMode(ZeroUiSettings settings) {
  if (settings.glassMode != ZeroGlassMode.off) {
    return settings.glassMode;
  }
  return zeroGlassModeForCardMaterial(settings.extras.bgCards);
}

ZeroCardMaterial zeroCardMaterialForGlass(ZeroGlassMode mode) {
  return switch (mode) {
    ZeroGlassMode.off => ZeroCardMaterial.solid,
    ZeroGlassMode.frosted => ZeroCardMaterial.blur,
    ZeroGlassMode.liquid => ZeroCardMaterial.liquid,
    ZeroGlassMode.hyper => ZeroCardMaterial.hyper,
  };
}

ZeroGlassMode zeroGlassModeForCardMaterial(ZeroCardMaterial material) {
  return switch (material) {
    ZeroCardMaterial.solid => ZeroGlassMode.off,
    ZeroCardMaterial.blur => ZeroGlassMode.frosted,
    ZeroCardMaterial.liquid => ZeroGlassMode.liquid,
    ZeroCardMaterial.hyper => ZeroGlassMode.hyper,
  };
}

ZeroUiSettings zeroNormalizeGlassSettings(ZeroUiSettings settings) {
  if (settings.glassMode != ZeroGlassMode.off) {
    final material = zeroCardMaterialForGlass(settings.glassMode);
    if (settings.extras.bgCards == material) {
      return settings;
    }
    return settings.copyWith(extras: settings.extras.copyWith(bgCards: material));
  }
  if (settings.extras.bgCards != ZeroCardMaterial.solid) {
    return settings.copyWith(glassMode: zeroGlassModeForCardMaterial(settings.extras.bgCards));
  }
  return settings;
}
enum ZeroListDensity {
  standard('list_density_standard'),
  compact('list_density_compact');

  const ZeroListDensity(this.labelKey);
  final String labelKey;
}

enum ZeroTopBarStyle {
  large('top_bar_large'),
  compact('top_bar_compact');

  const ZeroTopBarStyle(this.labelKey);
  final String labelKey;
}

enum ZeroDialogPosition {
  bottom('dialog_position_bottom'),
  center('dialog_position_center');

  const ZeroDialogPosition(this.labelKey);
  final String labelKey;
}

enum ZeroIconStyle {
  line('icon_style_line'),
  filled('icon_style_filled'),
  tinted('icon_style_tinted'),
  colorful('icon_style_colorful');

  const ZeroIconStyle(this.labelKey);
  final String labelKey;
}

enum ZeroPredictiveBack {
  off('predictive_back_off'),
  official('predictive_back_official'),
  custom('predictive_back_custom');

  const ZeroPredictiveBack(this.labelKey);
  final String labelKey;
}

enum ZeroPageTransition {
  slide('page_transition_slide'),
  slideFade('page_transition_slide_fade');

  const ZeroPageTransition(this.labelKey);
  final String labelKey;
}

enum ZeroNavLabelMode {
  iconAndText('nav_labels_all'),
  selectedOnly('nav_labels_selected'),
  iconOnly('nav_labels_none');

  const ZeroNavLabelMode(this.labelKey);
  final String labelKey;
}

enum ZeroHomeTitle {
  appName('home_title_app_name'),
  greeting('home_title_greeting'),
  hidden('home_title_hidden');

  const ZeroHomeTitle(this.labelKey);
  final String labelKey;
}

enum ZeroWideNav {
  rail('wide_nav_rail'),
  bottom('wide_nav_bottom');

  const ZeroWideNav(this.labelKey);
  final String labelKey;
}

enum ZeroBackgroundScope {
  home('home_bg_scope_home'),
  all('home_bg_scope_all');

  const ZeroBackgroundScope(this.labelKey);
  final String labelKey;
}

enum ZeroNavTab {
  timeline('photos'),
  search('search'),
  albums('albums'),
  library('library');

  const ZeroNavTab(this.defaultLabel);
  final String defaultLabel;

  bool get removable => this != timeline;
}

enum ZeroHomeCard {
  status('status'),
  device('device'),
  server('server'),
  appearance('appearance');

  const ZeroHomeCard(this.id);
  final String id;
}

class ZeroKeyColor {
  const ZeroKeyColor(this.labelKey, this.argb);
  final String labelKey;
  final int argb;
}

const List<ZeroKeyColor> zeroKeyColors = [
  ZeroKeyColor('monet_color_red', 0xFFE5484D),
  ZeroKeyColor('monet_color_pink', 0xFFD6409F),
  ZeroKeyColor('monet_color_purple', 0xFF8E4EC6),
  ZeroKeyColor('monet_color_deep_purple', 0xFF6E56CF),
  ZeroKeyColor('monet_color_indigo', 0xFF3E63DD),
  ZeroKeyColor('monet_color_blue', 0xFF1B6BFF),
  ZeroKeyColor('monet_color_cyan', 0xFF05A2C2),
  ZeroKeyColor('monet_color_teal', 0xFF12A594),
  ZeroKeyColor('monet_color_green', 0xFF30A46C),
  ZeroKeyColor('monet_color_yellow', 0xFFF5D90A),
  ZeroKeyColor('monet_color_amber', 0xFFFFB224),
  ZeroKeyColor('monet_color_orange', 0xFFF76808),
  ZeroKeyColor('monet_color_brown', 0xFFAD7F58),
  ZeroKeyColor('monet_color_blue_grey', 0xFF687D91),
  ZeroKeyColor('monet_color_sakura', 0xFFF5A3B7),
];

const int zeroKeyColorWallpaper = 0;
const int zeroKeyColorBackground = 1;
const int defaultCustomKeyColor = 0xFF1B6BFF;
const int kZeroUiScaleMin = 80;
const int kZeroUiScaleMax = 110;
const List<int> kZeroUiScaleKeyPoints = [80, 90, 100, 110];
const List<int> kZeroDimLevels = [0, 20, 40, 60];
const List<int> kZeroBackgroundBlurLevels = [0, 1, 2, 3];
const int kZeroGlassIntensityMin = 25;
const int kZeroGlassIntensityMax = 200;
const int kZeroRefreshRateMax = -1;
const int kZeroRefreshRateSystem = 0;

T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  if (name is! String) {
    return fallback;
  }
  for (final value in values) {
    if (value.name == name) {
      return value;
    }
  }
  return fallback;
}

int _intOr(Object? value, int fallback) => value is int ? value : fallback;
bool _boolOr(Object? value, bool fallback) => value is bool ? value : fallback;
String _stringOr(Object? value, String fallback) => value is String ? value : fallback;

class ZeroAppearanceExtras {
  const ZeroAppearanceExtras({
    this.navLabels = ZeroNavLabelMode.iconOnly,
    this.uiScale = 100,
    this.smoothCorners = true,
    this.pageTransition = ZeroPageTransition.slide,
    this.haptics = true,
    this.listDensity = ZeroListDensity.standard,
    this.bgBlur = 0,
    this.bgCards = ZeroCardMaterial.solid,
    this.bgScope = ZeroBackgroundScope.home,
    this.topBar = ZeroTopBarStyle.large,
    this.topBarBlur = false,
    this.elasticScroll = true,
    this.homeTitle = ZeroHomeTitle.appName,
    this.wideNav = ZeroWideNav.rail,
    this.dialogPosition = ZeroDialogPosition.bottom,
    this.refreshRate = kZeroRefreshRateMax,
  });

  final ZeroNavLabelMode navLabels;
  final int uiScale;
  final bool smoothCorners;
  final ZeroPageTransition pageTransition;
  final bool haptics;
  final ZeroListDensity listDensity;
  final int bgBlur;
  final ZeroCardMaterial bgCards;
  final ZeroBackgroundScope bgScope;
  final ZeroTopBarStyle topBar;
  final bool topBarBlur;
  final bool elasticScroll;
  final ZeroHomeTitle homeTitle;
  final ZeroWideNav wideNav;
  final ZeroDialogPosition dialogPosition;
  final int refreshRate;

  ZeroAppearanceExtras copyWith({
    ZeroNavLabelMode? navLabels,
    int? uiScale,
    bool? smoothCorners,
    ZeroPageTransition? pageTransition,
    bool? haptics,
    ZeroListDensity? listDensity,
    int? bgBlur,
    ZeroCardMaterial? bgCards,
    ZeroBackgroundScope? bgScope,
    ZeroTopBarStyle? topBar,
    bool? topBarBlur,
    bool? elasticScroll,
    ZeroHomeTitle? homeTitle,
    ZeroWideNav? wideNav,
    ZeroDialogPosition? dialogPosition,
    int? refreshRate,
  }) {
    return ZeroAppearanceExtras(
      navLabels: navLabels ?? this.navLabels,
      uiScale: uiScale ?? this.uiScale,
      smoothCorners: smoothCorners ?? this.smoothCorners,
      pageTransition: pageTransition ?? this.pageTransition,
      haptics: haptics ?? this.haptics,
      listDensity: listDensity ?? this.listDensity,
      bgBlur: bgBlur ?? this.bgBlur,
      bgCards: bgCards ?? this.bgCards,
      bgScope: bgScope ?? this.bgScope,
      topBar: topBar ?? this.topBar,
      topBarBlur: topBarBlur ?? this.topBarBlur,
      elasticScroll: elasticScroll ?? this.elasticScroll,
      homeTitle: homeTitle ?? this.homeTitle,
      wideNav: wideNav ?? this.wideNav,
      dialogPosition: dialogPosition ?? this.dialogPosition,
      refreshRate: refreshRate ?? this.refreshRate,
    );
  }

  Map<String, Object?> toJson() => {
    'navLabels': navLabels.name,
    'uiScale': uiScale,
    'smoothCorners': smoothCorners,
    'pageTransition': pageTransition.name,
    'haptics': haptics,
    'listDensity': listDensity.name,
    'bgBlur': bgBlur,
    'bgCards': bgCards.name,
    'bgScope': bgScope.name,
    'topBar': topBar.name,
    'topBarBlur': topBarBlur,
    'elasticScroll': elasticScroll,
    'homeTitle': homeTitle.name,
    'wideNav': wideNav.name,
    'dialogPosition': dialogPosition.name,
    'refreshRate': refreshRate,
  };

  factory ZeroAppearanceExtras.fromJson(Map<String, Object?> json) {
    const defaults = ZeroAppearanceExtras();
    return ZeroAppearanceExtras(
      navLabels: _enumByName(ZeroNavLabelMode.values, json['navLabels'], defaults.navLabels),
      uiScale: _intOr(json['uiScale'], defaults.uiScale).clamp(kZeroUiScaleMin, kZeroUiScaleMax).toInt(),
      smoothCorners: _boolOr(json['smoothCorners'], defaults.smoothCorners),
      pageTransition: _enumByName(ZeroPageTransition.values, json['pageTransition'], defaults.pageTransition),
      haptics: _boolOr(json['haptics'], defaults.haptics),
      listDensity: _enumByName(ZeroListDensity.values, json['listDensity'], defaults.listDensity),
      bgBlur: _intOr(json['bgBlur'], defaults.bgBlur).clamp(0, 3).toInt(),
      bgCards: _enumByName(ZeroCardMaterial.values, json['bgCards'], defaults.bgCards),
      bgScope: _enumByName(ZeroBackgroundScope.values, json['bgScope'], defaults.bgScope),
      topBar: _enumByName(ZeroTopBarStyle.values, json['topBar'], defaults.topBar),
      topBarBlur: _boolOr(json['topBarBlur'], defaults.topBarBlur),
      elasticScroll: _boolOr(json['elasticScroll'], defaults.elasticScroll),
      homeTitle: _enumByName(ZeroHomeTitle.values, json['homeTitle'], defaults.homeTitle),
      wideNav: _enumByName(ZeroWideNav.values, json['wideNav'], defaults.wideNav),
      dialogPosition: _enumByName(ZeroDialogPosition.values, json['dialogPosition'], defaults.dialogPosition),
      refreshRate: _intOr(json['refreshRate'], defaults.refreshRate),
    );
  }

  static const deviceOwnedFields = {'bgBlur', 'bgCards', 'bgScope', 'refreshRate'};

  ZeroAppearanceExtras keepDeviceOwned(ZeroAppearanceExtras current) {
    return copyWith(
      bgBlur: current.bgBlur,
      bgCards: current.bgCards,
      bgScope: current.bgScope,
      refreshRate: current.refreshRate,
    );
  }
}

class ZeroUiSettings {
  const ZeroUiSettings({
    this.uiStyle = ZeroUiStyle.miuix,
    this.monet = false,
    this.monetKeyColor = zeroKeyColorWallpaper,
    this.monetPaletteStyle = ZeroPaletteStyle.tonalSpot,
    this.colorSpec = ZeroColorSpec.auto,
    this.pureBlack = false,
    this.reduceMotion = ZeroMotionMode.system,
    this.glassMode = ZeroGlassMode.off,
    this.glassIntensity = 100,
    this.predictiveBack = ZeroPredictiveBack.custom,
    this.iconStyle = ZeroIconStyle.filled,
    this.homeBackground = '',
    this.homeBackgroundHistory = const [],
    this.homeBackgroundDim = 40,
    this.extras = const ZeroAppearanceExtras(),
    this.language = 0,
    this.crashLog = true,
    this.autoCheckUpdate = false,
    this.lastUpdateCheck = 0,
    this.navOrder = '',
    this.navHidden = '',
    this.homeOrder = '',
    this.homeHidden = '',
  });

  final ZeroUiStyle uiStyle;
  final bool monet;
  final int monetKeyColor;
  final ZeroPaletteStyle monetPaletteStyle;
  final ZeroColorSpec colorSpec;
  final bool pureBlack;
  final ZeroMotionMode reduceMotion;
  final ZeroGlassMode glassMode;
  final int glassIntensity;
  final ZeroPredictiveBack predictiveBack;
  final ZeroIconStyle iconStyle;
  final String homeBackground;
  final List<String> homeBackgroundHistory;
  final int homeBackgroundDim;
  final ZeroAppearanceExtras extras;
  final int language;
  final bool crashLog;
  final bool autoCheckUpdate;
  final int lastUpdateCheck;
  final String navOrder;
  final String navHidden;
  final String homeOrder;
  final String homeHidden;

  bool get hasBackground => homeBackground.isNotEmpty;

  ZeroUiSettings copyWith({
    ZeroUiStyle? uiStyle,
    bool? monet,
    int? monetKeyColor,
    ZeroPaletteStyle? monetPaletteStyle,
    ZeroColorSpec? colorSpec,
    bool? pureBlack,
    ZeroMotionMode? reduceMotion,
    ZeroGlassMode? glassMode,
    int? glassIntensity,
    ZeroPredictiveBack? predictiveBack,
    ZeroIconStyle? iconStyle,
    String? homeBackground,
    List<String>? homeBackgroundHistory,
    int? homeBackgroundDim,
    ZeroAppearanceExtras? extras,
    int? language,
    bool? crashLog,
    bool? autoCheckUpdate,
    int? lastUpdateCheck,
    String? navOrder,
    String? navHidden,
    String? homeOrder,
    String? homeHidden,
  }) {
    return ZeroUiSettings(
      uiStyle: uiStyle ?? this.uiStyle,
      monet: monet ?? this.monet,
      monetKeyColor: monetKeyColor ?? this.monetKeyColor,
      monetPaletteStyle: monetPaletteStyle ?? this.monetPaletteStyle,
      colorSpec: colorSpec ?? this.colorSpec,
      pureBlack: pureBlack ?? this.pureBlack,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      glassMode: glassMode ?? this.glassMode,
      glassIntensity: glassIntensity ?? this.glassIntensity,
      predictiveBack: predictiveBack ?? this.predictiveBack,
      iconStyle: iconStyle ?? this.iconStyle,
      homeBackground: homeBackground ?? this.homeBackground,
      homeBackgroundHistory: homeBackgroundHistory ?? this.homeBackgroundHistory,
      homeBackgroundDim: homeBackgroundDim ?? this.homeBackgroundDim,
      extras: extras ?? this.extras,
      language: language ?? this.language,
      crashLog: crashLog ?? this.crashLog,
      autoCheckUpdate: autoCheckUpdate ?? this.autoCheckUpdate,
      lastUpdateCheck: lastUpdateCheck ?? this.lastUpdateCheck,
      navOrder: navOrder ?? this.navOrder,
      navHidden: navHidden ?? this.navHidden,
      homeOrder: homeOrder ?? this.homeOrder,
      homeHidden: homeHidden ?? this.homeHidden,
    );
  }

  Map<String, Object?> toJson() => {
    'version': 1,
    'uiStyle': uiStyle.name,
    'monet': monet,
    'monetKeyColor': monetKeyColor,
    'monetPaletteStyle': monetPaletteStyle.name,
    'colorSpec': colorSpec.name,
    'pureBlack': pureBlack,
    'reduceMotion': reduceMotion.name,
    'glassMode': glassMode.name,
    'glassIntensity': glassIntensity,
    'predictiveBack': predictiveBack.name,
    'iconStyle': iconStyle.name,
    'homeBackground': homeBackground,
    'homeBackgroundHistory': homeBackgroundHistory,
    'homeBackgroundDim': homeBackgroundDim,
    'extras': extras.toJson(),
    'language': language,
    'crashLog': crashLog,
    'autoCheckUpdate': autoCheckUpdate,
    'lastUpdateCheck': lastUpdateCheck,
    'navOrder': navOrder,
    'navHidden': navHidden,
    'homeOrder': homeOrder,
    'homeHidden': homeHidden,
  };

  factory ZeroUiSettings.fromJson(Map<String, Object?> json) {
    const defaults = ZeroUiSettings();
    final history = json['homeBackgroundHistory'];
    final extrasJson = json['extras'];
    return ZeroUiSettings(
      uiStyle: _enumByName(ZeroUiStyle.values, json['uiStyle'], defaults.uiStyle),
      monet: _boolOr(json['monet'], defaults.monet),
      monetKeyColor: _intOr(json['monetKeyColor'], defaults.monetKeyColor),
      monetPaletteStyle: _enumByName(ZeroPaletteStyle.values, json['monetPaletteStyle'], defaults.monetPaletteStyle),
      colorSpec: _enumByName(ZeroColorSpec.values, json['colorSpec'], defaults.colorSpec),
      pureBlack: _boolOr(json['pureBlack'], defaults.pureBlack),
      reduceMotion: _enumByName(ZeroMotionMode.values, json['reduceMotion'], defaults.reduceMotion),
      glassMode: _enumByName(ZeroGlassMode.values, json['glassMode'], defaults.glassMode),
      glassIntensity: _intOr(json['glassIntensity'], defaults.glassIntensity).clamp(
        kZeroGlassIntensityMin,
        kZeroGlassIntensityMax,
      ).toInt(),
      predictiveBack: _enumByName(ZeroPredictiveBack.values, json['predictiveBack'], defaults.predictiveBack),
      iconStyle: _enumByName(ZeroIconStyle.values, json['iconStyle'], defaults.iconStyle),
      homeBackground: _stringOr(json['homeBackground'], defaults.homeBackground),
      homeBackgroundHistory: history is List ? history.whereType<String>().toList() : defaults.homeBackgroundHistory,
      homeBackgroundDim: _intOr(json['homeBackgroundDim'], defaults.homeBackgroundDim).clamp(0, 100).toInt(),
      extras: extrasJson is Map
          ? ZeroAppearanceExtras.fromJson(extrasJson.cast<String, Object?>())
          : defaults.extras,
      language: _intOr(json['language'], defaults.language).clamp(0, 3).toInt(),
      crashLog: _boolOr(json['crashLog'], defaults.crashLog),
      autoCheckUpdate: _boolOr(json['autoCheckUpdate'], defaults.autoCheckUpdate),
      lastUpdateCheck: _intOr(json['lastUpdateCheck'], defaults.lastUpdateCheck),
      navOrder: _stringOr(json['navOrder'], defaults.navOrder),
      navHidden: _stringOr(json['navHidden'], defaults.navHidden),
      homeOrder: _stringOr(json['homeOrder'], defaults.homeOrder),
      homeHidden: _stringOr(json['homeHidden'], defaults.homeHidden),
    );
  }

  ZeroUiSettings withDefaultAppearance() {
    const defaults = ZeroUiSettings();
    return copyWith(
      uiStyle: defaults.uiStyle,
      monet: defaults.monet,
      monetKeyColor: defaults.monetKeyColor,
      monetPaletteStyle: defaults.monetPaletteStyle,
      colorSpec: defaults.colorSpec,
      pureBlack: defaults.pureBlack,
      reduceMotion: defaults.reduceMotion,
      glassMode: defaults.glassMode,
      glassIntensity: defaults.glassIntensity,
      predictiveBack: defaults.predictiveBack,
      iconStyle: defaults.iconStyle,
      homeBackground: defaults.homeBackground,
      homeBackgroundDim: defaults.homeBackgroundDim,
      extras: defaults.extras,
    );
  }

  List<ZeroNavTab> _parseTabs(String csv) {
    final result = <ZeroNavTab>[];
    for (final part in csv.split(',')) {
      for (final tab in ZeroNavTab.values) {
        if (tab.name == part && !result.contains(tab)) {
          result.add(tab);
        }
      }
    }
    return result;
  }

  ({List<ZeroNavTab> order, List<ZeroNavTab> hidden}) navLayout() {
    final hidden = _parseTabs(navHidden).where((tab) => tab.removable).toList();
    final saved = _parseTabs(navOrder).where((tab) => !hidden.contains(tab)).toList();
    final order = [...saved];
    for (final tab in ZeroNavTab.values) {
      if (!saved.contains(tab) && !hidden.contains(tab)) {
        var index = ZeroNavTab.values.indexOf(tab);
        if (index > order.length) {
          index = order.length;
        }
        order.insert(index, tab);
      }
    }
    return (order: order, hidden: hidden);
  }

  List<ZeroHomeCard> _parseCards(String csv) {
    final result = <ZeroHomeCard>[];
    for (final part in csv.split(',')) {
      for (final card in ZeroHomeCard.values) {
        if (card.id == part && !result.contains(card)) {
          result.add(card);
        }
      }
    }
    return result;
  }

  ({List<ZeroHomeCard> order, List<ZeroHomeCard> hidden}) homeLayout() {
    final hidden = _parseCards(homeHidden);
    final saved = _parseCards(homeOrder).where((card) => !hidden.contains(card)).toList();
    final order = [...saved];
    for (final card in ZeroHomeCard.values) {
      if (!saved.contains(card) && !hidden.contains(card)) {
        order.add(card);
      }
    }
    return (order: order, hidden: hidden);
  }
}

class ZeroAppearanceCode {
  static const String prefix = 'ZUI1-';
  static final RegExp _pattern = RegExp(r'ZUI1-[A-Za-z0-9_-]+');

  static String export(ZeroUiSettings settings, String themeMode) {
    final payload = <String, Object?>{
      'themeMode': themeMode,
      'uiStyle': settings.uiStyle.name,
      'monet': settings.monet,
      'monetKeyColor': settings.monetKeyColor,
      'monetPaletteStyle': settings.monetPaletteStyle.name,
      'colorSpec': settings.colorSpec.name,
      'pureBlack': settings.pureBlack,
      'reduceMotion': settings.reduceMotion.name,
      'glassMode': settings.glassMode.name,
      'glassIntensity': settings.glassIntensity,
      'predictiveBack': settings.predictiveBack.name,
      'iconStyle': settings.iconStyle.name,
      'extras': settings.extras.toJson(),
    };
    final encoded = base64Url.encode(utf8.encode(jsonEncode(payload))).replaceAll('=', '');
    return prefix + encoded;
  }

  static ({ZeroUiSettings settings, String? themeMode})? apply(ZeroUiSettings current, String text) {
    final match = _pattern.firstMatch(text)?.group(0);
    if (match == null) {
      return null;
    }
    try {
      final body = match.substring(prefix.length);
      final normalized = base64Url.normalize(body);
      final decoded = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (decoded is! Map) {
        return null;
      }
      final payload = decoded.cast<String, Object?>();
      final extrasJson = payload['extras'];
      final extras = extrasJson is Map
          ? ZeroAppearanceExtras.fromJson(extrasJson.cast<String, Object?>())
          : current.extras;
      final applied = current.copyWith(
        uiStyle: _enumByName(ZeroUiStyle.values, payload['uiStyle'], current.uiStyle),
        monet: _boolOr(payload['monet'], current.monet),
        monetKeyColor: _intOr(payload['monetKeyColor'], current.monetKeyColor),
        monetPaletteStyle: _enumByName(
          ZeroPaletteStyle.values,
          payload['monetPaletteStyle'],
          current.monetPaletteStyle,
        ),
        colorSpec: _enumByName(ZeroColorSpec.values, payload['colorSpec'], current.colorSpec),
        pureBlack: _boolOr(payload['pureBlack'], current.pureBlack),
        reduceMotion: _enumByName(ZeroMotionMode.values, payload['reduceMotion'], current.reduceMotion),
        glassMode: _enumByName(ZeroGlassMode.values, payload['glassMode'], current.glassMode),
        glassIntensity: _intOr(payload['glassIntensity'], current.glassIntensity).clamp(
          kZeroGlassIntensityMin,
          kZeroGlassIntensityMax,
        ).toInt(),
        predictiveBack: _enumByName(ZeroPredictiveBack.values, payload['predictiveBack'], current.predictiveBack),
        iconStyle: _enumByName(ZeroIconStyle.values, payload['iconStyle'], current.iconStyle),
        extras: extras.keepDeviceOwned(current.extras),
      );
      final mode = payload['themeMode'];
      return (settings: applied, themeMode: mode is String ? mode : null);
    } catch (_) {
      return null;
    }
  }
}
