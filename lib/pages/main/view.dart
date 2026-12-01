import 'dart:io';

import 'package:vellapili/common/design_tokens.dart';
import 'package:vellapili/common/style.dart';
import 'package:vellapili/common/widgets/ds_logo.dart';
import 'package:vellapili/common/widgets/floating_navigation_bar.dart';
import 'package:vellapili/common/widgets/flutter/pop_scope.dart';
import 'package:vellapili/common/widgets/image/network_img_layer.dart';
import 'package:vellapili/common/widgets/main_layout.dart';
import 'package:vellapili/common/widgets/route_aware_mixin.dart';
import 'package:vellapili/models/common/nav_bar_config.dart';
import 'package:vellapili/pages/home/view.dart';
import 'package:vellapili/pages/main/controller.dart';
import 'package:vellapili/utils/android/bindings.g.dart';
import 'package:vellapili/utils/app_scheme.dart';
import 'package:vellapili/utils/desktop/tray_controller.dart';
import 'package:vellapili/utils/desktop/window_controller.dart';
import 'package:vellapili/utils/extension/theme_ext.dart';
import 'package:vellapili/utils/mobile_observer.dart';
import 'package:vellapili/utils/platform_utils.dart';
import 'package:vellapili/utils/storage.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nativeapi/nativeapi.dart' as nativeapi;

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends PopScopeState<MainApp>
    with RouteAware, RouteAwareMixin, WidgetsBindingObserver {
  final _mainController = Get.put(MainController());
  late EdgeInsets _padding;
  late ColorScheme _colorScheme;
  Brightness? _brightness;

  @override
  bool get initCanPop => false;

  @override
  void initState() {
    super.initState();
    addObserverMobile(this);
    if (Platform.isMacOS) {
      HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    }
    if (PlatformUtils.isDesktop) {
      WindowController.instance.init();
      TrayController.instance.init();
    }
    if (!Platform.isMacOS) {
      PiliScheme.init();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.viewPaddingOf(context);
    _colorScheme = ColorScheme.of(context);
    final brightness = _colorScheme.brightness;
    NetworkImgLayer.reduce =
        NetworkImgLayer.reduceLuxColor != null && brightness.isDark;
    if (PlatformUtils.isDesktop) {
      if (_brightness != brightness) {
        _brightness = brightness;
        nativeapi.Application.instance.setBrightness(
          brightness == .dark ? .dark : .light,
        );
      }
    }
    if (!_mainController.useSideBar) {
      _mainController.useBottomNav = MediaQuery.isPortraitOf(context);
    }
  }

  @override
  void didPopNext() {
    addObserverMobile(this);
    _mainController
      ..checkUnreadDynamic()
      ..checkDefaultSearch(true)
      ..checkUnread(_mainController.useBottomNav);
    super.didPopNext();
  }

  @override
  void didPushNext() {
    removeObserverMobile(this);
    super.didPushNext();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _mainController
        ..checkUnreadDynamic()
        ..checkDefaultSearch(true)
        ..checkUnread(_mainController.useBottomNav);
    }
  }

  @override
  void dispose() {
    if (Platform.isMacOS) {
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    }
    if (PlatformUtils.isDesktop) {
      WindowController.instance.dispose();
      TrayController.instance.dispose();
    }
    removeObserverMobile(this);
    PiliScheme.listener?.cancel();
    GStorage.close();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    return event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.keyR &&
        HardwareKeyboard.instance.isMetaPressed &&
        _mainController.refreshRecommendations();
  }

  @pragma('vm:prefer-inline')
  static void _onBack() {
    if (Platform.isAndroid) {
      AndroidHelper.back();
    }
  }

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (_mainController.directExitOnBack) {
      _onBack();
    } else {
      if (_mainController.selectedIndex.value != 0) {
        _mainController
          ..setIndex(0)
          ..barOffset?.value = 0.0
          ..showBottomBar?.value = true
          ..setSearchBar();
      } else {
        _onBack();
      }
    }
  }

  Widget? get _bottomNav {
    Widget? bottomNav;
    if (_mainController.navigationBars.length > 1) {
      if (_mainController.floatingNavBar) {
        bottomNav = Obx(
          () => FloatingNavigationBar(
            onDestinationSelected: _mainController.setIndex,
            selectedIndex: _mainController.selectedIndex.value,
            destinations: _mainController.navigationBars
                .map(
                  (e) => FloatingNavigationDestination(
                    label: e.label,
                    icon: _buildIcon(type: e),
                    selectedIcon: _buildIcon(type: e, selected: true),
                  ),
                )
                .toList(),
          ),
        );
      } else if (_mainController.enableMYBar) {
        bottomNav = Obx(
          () => NavigationBar(
            maintainBottomViewPadding: true,
            onDestinationSelected: _mainController.setIndex,
            selectedIndex: _mainController.selectedIndex.value,
            destinations: _mainController.navigationBars
                .map(
                  (e) => NavigationDestination(
                    label: e.label,
                    icon: _buildIcon(type: e),
                    selectedIcon: _buildIcon(type: e, selected: true),
                  ),
                )
                .toList(),
          ),
        );
      } else {
        bottomNav = Obx(
          () => BottomNavigationBar(
            currentIndex: _mainController.selectedIndex.value,
            onTap: _mainController.setIndex,
            iconSize: 16,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            type: .fixed,
            items: _mainController.navigationBars
                .map(
                  (e) => BottomNavigationBarItem(
                    label: e.label,
                    icon: _buildIcon(type: e),
                    activeIcon: _buildIcon(type: e, selected: true),
                  ),
                )
                .toList(),
          ),
        );
      }

      if (_mainController.hideBottomBar) {
        if (_mainController.barOffset case final barOffset?) {
          return Obx(
            () => FractionalTranslation(
              translation: Offset(
                0.0,
                barOffset.value / Style.topBarHeight,
              ),
              child: bottomNav,
            ),
          );
        }
        if (_mainController.showBottomBar case final showBottomBar?) {
          return Obx(
            () => AnimatedSlide(
              curve: Curves.easeInOutCubicEmphasized,
              duration: const Duration(milliseconds: 500),
              offset: Offset(0, showBottomBar.value ? 0 : 1),
              child: bottomNav,
            ),
          );
        }
      }
    }

    return bottomNav;
  }

  Widget _sideBar() {
    if (_mainController.navigationBars.length > 1) {
      if (MediaQuery.isTabletOf(context) && _mainController.optTabletNav) {
        return Padding(
          padding: const .only(top: 25),
          child: MediaQuery.removePadding(
            context: context,
            removeRight: true,
            child: Obx(
              () => DrawerTheme(
                data: DrawerThemeData(
                  width:
                      (_mainController.hideSideBarLabel ? 80 : 130) +
                      _padding.left,
                ),
                child: NavigationDrawer(
                  /// apply `lib/scripts/navigation_drawer.patch`
                  flex: 5,
                  backgroundColor: Colors.transparent,
                  onDestinationSelected: _mainController.setIndex,
                  selectedIndex: _mainController.selectedIndex.value,
                  header: Expanded(flex: 4, child: userAndSearchVertical()),
                  tilePadding: const .symmetric(vertical: 5, horizontal: 12),
                  indicatorShape: _mainController.hideSideBarLabel
                      ? const RoundedRectangleBorder(
                          borderRadius: .all(.circular(12)),
                        )
                      : const RoundedRectangleBorder(
                          borderRadius: .all(.circular(16)),
                        ),
                  children: _mainController.navigationBars
                      .map(
                        (e) => NavigationDrawerDestination(
                          label: _mainController.hideSideBarLabel
                              ? Semantics(
                                  label: e.label,
                                  child: const SizedBox.shrink(),
                                )
                              : Text(e.label),
                          icon: _buildIcon(type: e),
                          selectedIcon: _buildIcon(
                            type: e,
                            selected: true,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        );
      }
      return Obx(() => _dsRail(context));
    }
    return Container(
      width: 80,
      margin: .only(top: 12 + _padding.top, left: _padding.left),
      child: userAndSearchVertical(),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (_mainController.mainTabBarView) {
      child = TabBarView(
        controller: _mainController.controller,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: _mainController.useBottomNav ? .horizontal : .vertical,
        children: _mainController.navigationBars.map((i) => i.page).toList(),
      );
    } else {
      child = Obx(() {
        final index = _mainController.selectedIndex.value;
        return Stack(
          children: [
            for (var i = 0; i < _mainController.navigationBars.length; i++)
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: i != index,
                  child: ExcludeSemantics(
                    excluding: i != index,
                    // AnimatedOpacity 必须在 TickerMode 外层：
                    // 反过来写的话，页面一变成非选中，它的 ticker 立刻被静音，
                    // 淡出动画跑不动，旧页面会一直卡在 opacity 1 上。
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      opacity: i == index ? 1.0 : 0.0,
                      child: TickerMode(
                        enabled: i == index,
                        child: _mainController.navigationBars[i].page,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      });
    }

    Widget? sideBar;
    Widget? bottomNav;
    final EdgeInsets padding;
    if (_mainController.useBottomNav) {
      bottomNav = _bottomNav;
      if (bottomNav != null) {
        bottomNav = MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: bottomNav,
        );
      }
      padding = _padding.copyWith(bottom: 0);
    } else {
      sideBar = _sideBar();
      padding = .only(top: _padding.top, right: _padding.right);
    }

    child = Material(
      child: MainLayout(
        sideBar: sideBar,
        bottomNav: bottomNav,
        body: Padding(padding: padding, child: child),
      ),
    );

    if (PlatformUtils.isMobile) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: _colorScheme.brightness,
          statusBarIconBrightness: _colorScheme.brightness.reverse,
          systemStatusBarContrastEnforced: false,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: _colorScheme.brightness.reverse,
        ),
        child: child,
      );
    }

    return child;
  }

  Widget _buildIcon({required NavigationBarType type, bool selected = false}) {
    final icon = selected ? type.selectIcon : type.icon;
    return type == .dynamics
        ? Obx(
            () {
              final dynCount = _mainController.dynCount.value;
              return Badge(
                isLabelVisible: dynCount > 0,
                label: _mainController.dynamicBadgeMode == .number
                    ? Text(dynCount.toString())
                    : null,
                padding: const .symmetric(horizontal: 6),
                child: icon,
              );
            },
          )
        : icon;
  }

  /// 自绘侧栏。
  ///
  /// 选中块和左侧竖条各自只有一份，定位在图标层下面，
  /// 靠 AnimatedPositioned 跟随 selectedIndex 滑动，
  /// 这样切换时看到的是「一块移动」而不是「两块交替」。
  Widget _dsRail(BuildContext context) {
    final scheme = ColorScheme.of(context);
    final bars = _mainController.navigationBars;
    final selected = _mainController.selectedIndex.value;

    const extent = Ds.railItemExtent;
    const size = Ds.railItemSize;
    const width = Ds.sidebarWidth;

    return SizedBox(
      width: width,
      child: CustomPaint(
        painter: _RailEdgePainter(
          color: scheme.outline.withValues(alpha: 0.06),
        ),
        child: Column(
          children: [
            // 留出窗口左上角交通灯的高度，两个平台保持一致，
            // 免得 Windows 上调好间距、macOS 上又被三个圆压住
            const SizedBox(height: 52),
            const DsLogo(size: 32),
            const SizedBox(height: 24),
            userAndSearchVertical(),
            const SizedBox(height: 24),
            SizedBox(
              width: width,
              height: extent * bars.length,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // 左侧竖条，跟选中块同步滑动，但比选中块略慢一点，
                  // 形成「块先到、条跟上」的跟随感
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    left: 0,
                    top: selected * extent + (extent - 24) / 2,
                    child: Container(
                      width: 3,
                      height: 24,
                      decoration: BoxDecoration(
                        color: scheme.onSurface,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  // 选中块：easeOutBack 带一点回弹，滑动落地更「实」
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutBack,
                    left: (width - size) / 2,
                    top: selected * extent + (extent - size) / 2,
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  // 图标层，盖在选中块上面
                  Column(
                    children: [
                      for (var i = 0; i < bars.length; i++)
                        _RailItem(
                          selected: i == selected,
                          width: width,
                          height: extent,
                          onTap: () => _mainController.setIndex(i),
                          child: _buildIcon(
                            type: bars[i],
                            selected: i == selected,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget userAndSearchVertical() {
    return Column(
      children: [
        userAvatar(colorScheme: _colorScheme, mainController: _mainController),
        const SizedBox(height: 14),
        msgBadge(_mainController),
        const SizedBox(height: 6),
        IconButton(
          tooltip: '搜索',
          visualDensity: VisualDensity.comfortable,
          icon: const Icon(
            Icons.search_outlined,
            semanticLabel: '搜索',
          ),
          onPressed: () => Get.toNamed('/search'),
        ),
      ],
    );
  }
}

/// 侧栏右边线：顶部从交通灯下沿开始、底部留一段，整体是 ] 形，
/// 不切过左上角那三个圆。
class _RailEdgePainter extends CustomPainter {
  const _RailEdgePainter({required this.color});

  final Color color;

  static const double _top = 44;
  static const double _bottom = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    final x = size.width - 0.5;
    canvas.drawLine(Offset(x, _top), Offset(x, size.height - _bottom), paint);
  }

  @override
  bool shouldRepaint(_RailEdgePainter old) => old.color != color;
}

/// 侧栏单个导航项：悬停时图标放大并提亮，颜色走 150ms 补间。
class _RailItem extends StatefulWidget {
  const _RailItem({
    required this.child,
    required this.selected,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final Widget child;
  final bool selected;
  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  State<_RailItem> createState() => _RailItemState();
}

class _RailItemState extends State<_RailItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    // 颜色必须取自主题：写死 Ds.text / Ds.textMuted 是深色的值，
    // 浅色主题下会变成「浅底 + 浅图标」，选中块里那枚直接看不见
    final scheme = ColorScheme.of(context);
    final color = _hover || widget.selected
        ? scheme.onSurface
        : scheme.onSurfaceVariant;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: _hover ? 1.14 : 1.0),
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: color),
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                builder: (context, value, child) => IconTheme.merge(
                  data: IconThemeData(color: value ?? color),
                  child: child!,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}