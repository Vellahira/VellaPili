import 'package:figma_squircle/figma_squircle.dart';

export 'package:figma_squircle/figma_squircle.dart'
    show ClipSmoothRect, SmoothBorderRadius, SmoothRectangleBorder;

/// Apple 风格的连续曲率圆角。
///
/// 普通 BorderRadius 画出来是正圆弧，转角处曲率突变；
/// SmoothBorderRadius 是超椭圆，曲率连续，同样半径看着更饱满。
/// smoothing 0.6 是 iOS 系统的标准值，范围 0~1，0 等于普通圆角。
abstract final class DsShape {
  static const double smoothing = 0.6;

  static SmoothBorderRadius radius(double r) => SmoothBorderRadius(
    cornerRadius: r,
    cornerSmoothing: smoothing,
  );

  /// 小元素：时长角标、徽章
  static final small = SmoothRectangleBorder(borderRadius: radius(6));

  /// 输入框、搜索框
  static final input = SmoothRectangleBorder(borderRadius: radius(12));

  /// 卡片封面、缩略图
  static final card = SmoothRectangleBorder(borderRadius: radius(16));

  /// 面板、对话框、浮层
  static final panel = SmoothRectangleBorder(borderRadius: radius(20));
}
