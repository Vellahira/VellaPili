import 'package:vellapili/common/design_tokens.dart';
import 'package:vellapili/common/skeleton/video_card_v.dart';
import 'package:vellapili/common/sliver_single_child_delegate.dart';
import 'package:vellapili/common/style.dart';
import 'package:vellapili/common/widgets/flutter/refresh_indicator.dart';
import 'package:vellapili/common/widgets/loading_widget/http_error.dart';
import 'package:vellapili/common/widgets/scaffold/simple_scaffold.dart';
import 'package:vellapili/common/widgets/smooth_wheel_scroll.dart';
import 'package:vellapili/common/widgets/video_card/video_card_v.dart';
import 'package:vellapili/http/loading_state.dart';
import 'package:vellapili/pages/rcmd/controller.dart';
import 'package:vellapili/utils/grid.dart';
import 'package:vellapili/utils/platform_utils.dart';
import 'package:vellapili/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class RcmdPage extends StatefulWidget {
  const RcmdPage({super.key});

  @override
  State<RcmdPage> createState() => _RcmdPageState();
}

class _RcmdPageState extends State<RcmdPage>
    with AutomaticKeepAliveClientMixin {
  final controller = Get.put(RcmdController());

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = ColorScheme.of(context);
    final child = Container(
      clipBehavior: .hardEdge,
      margin: const .symmetric(horizontal: Style.safeSpace),
      decoration: const BoxDecoration(borderRadius: Style.mdRadius),
      child: refreshIndicator(
        key: controller.refreshKey,
        onRefresh: controller.onRefresh,
        child: SmoothWheelScroll(
          controller: controller.scrollController,
          child: CustomScrollView(
            controller: controller.scrollController,
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverPadding(
                padding: const .only(top: Style.cardSpace, bottom: 100),
                sliver: Obx(
                  () => _buildBody(
                    context,
                    colorScheme,
                    controller.loadingState.value,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (PlatformUtils.isDesktop && Pref.showRefreshFAB) {
      return ScaffoldLayout(
        body: child,
        fab: Padding(
          padding: const .only(
            right: kFloatingActionButtonMargin,
            bottom: 80 + kFloatingActionButtonMargin,
          ),
          child: FloatingActionButton(
            tooltip: '刷新',
            onPressed: controller.toTopAndRefresh,
            backgroundColor: colorScheme.secondaryContainer,
            foregroundColor: colorScheme.onSecondaryContainer,
            child: const Icon(Icons.refresh),
          ),
        ),
      );
    }
    return child;
  }

  /// 窗口越宽列数越多，但封顶 7 列。
  /// 不封顶的话 2560 宽会摊出 10 列，卡片小到看不清标题。
  int _columnCount(double gridWidth) {
    if (gridWidth < 640) return 2;
    if (gridWidth < 1000) return 3;
    if (gridWidth < 1400) return 4;
    if (gridWidth < 1900) return 5;
    if (gridWidth < 2400) return 6;
    return 7;
  }

  SliverGridDelegate _gridDelegate(BuildContext context) {
    const sideBar = Ds.sidebarWidth; // 64
    // 网格外层是 Container(margin: horizontal Style.safeSpace)，没有 40 的页边距
    const padding = Style.safeSpace * 2;
    const gap = Ds.gridGap; // 32

    final windowWidth = MediaQuery.sizeOf(context).width;
    final gridWidth = windowWidth - sideBar - padding;
    final columns = _columnCount(gridWidth);
    // 反算出单张卡片的宽度上限，交给原 delegate，
    // 这样列数就是我们算好的这个数。
    // +0.5 是防浮点误差：delegate 内部按 (宽 + 间距) / (extent + 间距) 向上取整，
    // 算出来正好等于 columns 时，一个 ulp 的误差就会把它顶成 columns + 1。
    final extent = (gridWidth - gap * (columns - 1)) / columns + 0.5;

    return SliverGridDelegateWithExtentAndRatio(
      mainAxisSpacing: gap,
      crossAxisSpacing: gap,
      maxCrossAxisExtent: extent,
      childAspectRatio: Style.aspectRatio,
      mainAxisExtent: MediaQuery.textScalerOf(context).scale(90),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ColorScheme colorScheme,
    LoadingState<List<dynamic>?> loadingState,
  ) {
    return switch (loadingState) {
      Loading() => _buildSkeleton(context),
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? SliverGrid.builder(
                gridDelegate: _gridDelegate(context),
                itemBuilder: (context, index) {
                  if (index == response.length - 1) {
                    controller.onLoadMore();
                  }
                  if (controller.lastRefreshAt != null) {
                    if (controller.lastRefreshAt == index) {
                      return GestureDetector(
                        onTap: () => controller
                          ..animateToTop()
                          ..onRefresh(),
                        child: Card(
                          child: Container(
                            alignment: Alignment.center,
                            padding: const .symmetric(horizontal: 10),
                            child: Text(
                              '上次看到这里\n点击刷新',
                              textAlign: .center,
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    final actualIndex = index > controller.lastRefreshAt!
                        ? index - 1
                        : index;
                    return VideoCardV(
                      videoItem: response[actualIndex],
                      onRemove: () {
                        if (controller.lastRefreshAt != null &&
                            actualIndex < controller.lastRefreshAt!) {
                          controller.lastRefreshAt =
                              controller.lastRefreshAt! - 1;
                        }
                        controller.loadingState
                          ..value.data!.removeAt(actualIndex)
                          ..refresh();
                      },
                    );
                  } else {
                    return VideoCardV(
                      videoItem: response[index],
                      onRemove: () => controller.loadingState
                        ..value.data!.removeAt(index)
                        ..refresh(),
                    );
                  }
                },
                itemCount: controller.lastRefreshAt != null
                    ? response.length + 1
                    : response.length,
              )
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }

  Widget _buildSkeleton(BuildContext context) => SliverGrid(
    gridDelegate: _gridDelegate(context),
    delegate: const SliverSingleChildDelegate(
      count: 10,
      child: VideoCardVSkeleton(),
    ),
  );
}
