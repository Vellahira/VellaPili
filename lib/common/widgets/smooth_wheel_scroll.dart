import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:material_ui/material_ui.dart';

/// 让鼠标滚轮滚起来有「追上去」的手感。
///
/// 说明两个实现上的坑（都实测确认过）：
///
/// 1. 不能靠抢 [PointerSignalResolver]：内层 Scrollable 在命中路径上比外层
///    Listener 先处理事件，先注册的回调获胜，外层注册的会被静默丢弃。
/// 2. 通知里的 `metrics` 是 [FixedScrollMetrics]，不是 [ScrollPosition]，
///    所以 `notification.metrics is ScrollPosition` 永远为假，
///    必须用 controller 去拿真正的 position。
///
/// 做法：收到滚轮事件后，等那个由它引起的 ScrollUpdate 到达时，
/// 把位置瞬间退回跳变前的值（这一下发生在 setPixels 期间、这一帧绘制之前，
/// 所以看不见），再每帧朝真正的目标靠近。
///
/// 只对鼠标滚轮生效，用户拖拽、滚动条、键盘翻页都走原生。
class SmoothWheelScroll extends StatefulWidget {
  const SmoothWheelScroll({
    super.key,
    required this.child,
    required this.controller,
    this.damping = 0.16,
  });

  final Widget child;

  /// 目标滚动视图的控制器。必须传：靠它拿 [ScrollPosition]。
  final ScrollController controller;

  /// 每帧向目标靠近的比例。
  /// 0.10 很绵、追得慢；0.28 很跟手、几乎看不出延迟。0.16 左右最像橡皮筋。
  final double damping;

  @override
  State<SmoothWheelScroll> createState() => _SmoothWheelScrollState();
}

class _SmoothWheelScrollState extends State<SmoothWheelScroll>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  /// 当前已经渲染出去的滚动位置（我们自己控制的那条线）。
  double _pixels = 0;

  /// 正在追的目标位置。
  double _target = 0;

  bool _running = false;

  /// 最近一次滚轮事件的时刻（微秒），用来判断某次 ScrollUpdate 是不是滚轮引起的。
  int _wheelAt = 0;

  /// jumpTo 退回去的时候会再发一次通知，用它避免递归处理。
  bool _rewinding = false;

  /// ticker 自己 jumpTo 引发的通知，别把它当成外部滚动把动画停掉。
  bool _selfJump = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  ScrollPosition? get _position {
    final controller = widget.controller;
    if (controller.hasClients) return controller.position;
    return null;
  }

  void _onTick(Duration _) {
    final pos = _position;
    if (pos == null || !pos.hasPixels) {
      _stop();
      return;
    }

    final delta = _target - pos.pixels;
    if (delta.abs() < 0.5) {
      _selfJump = true;
      pos.jumpTo(_target);
      _selfJump = false;
      _pixels = _target;
      _stop();
      return;
    }
    _pixels = pos.pixels + delta * widget.damping;
    _selfJump = true;
    pos.jumpTo(_pixels);
    _selfJump = false;
  }

  void _stop() {
    if (_ticker.isActive) _ticker.stop();
    _running = false;
  }

  /// 只记录「刚发生过滚轮」，不抢事件。
  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final pos = _position;
    if (pos == null || !pos.hasPixels) return;
    // _pixels 必须是跳变之前的位置，否则第一次滚轮会把列表退回顶部
    if (!_running) {
      _pixels = pos.pixels;
      _target = pos.pixels;
    }
    _wheelAt = DateTime.now().microsecondsSinceEpoch;
  }

  void _onNotification(ScrollNotification notification) {
    if (notification.depth != 0) return;
    final pos = _position;
    if (pos == null || !pos.hasPixels) return;

    // 我们自己 jumpTo 引发的那一次，直接忽略
    if (_rewinding || _selfJump) return;

    final wheelRecent =
        DateTime.now().microsecondsSinceEpoch - _wheelAt < 120000;

    if (notification is ScrollUpdateNotification) {
      final fromWheel = notification.dragDetails == null && wheelRecent;

      if (fromWheel) {
        _wheelAt = 0;
        // 原生已经跳到新位置了，把它退回上一帧看到的位置，
        // 再让 ticker 一帧一帧追过去。
        _target = pos.pixels;
        if ((_target - _pixels).abs() > 0.5) {
          _rewinding = true;
          pos.jumpTo(_pixels);
          _rewinding = false;
          if (!_running) {
            _running = true;
            _ticker.start();
          }
        }
        return;
      }

      // 用户拖拽 / 滚动条 / 其他来源：不干预。
      // 滚轮窗口期内不碰 _pixels —— 它是退回时用的基准，
      // 而 ScrollStart 之类可能已经带上跳变后的值了。
      if (!wheelRecent) {
        _stop();
        _pixels = pos.pixels;
        _target = pos.pixels;
      }
      return;
    }

    if (!wheelRecent && !_running) {
      _pixels = pos.pixels;
      _target = pos.pixels;
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        _onNotification(notification);
        return false;
      },
      child: Listener(
        onPointerSignal: _onPointerSignal,
        child: widget.child,
      ),
    );
  }
}
