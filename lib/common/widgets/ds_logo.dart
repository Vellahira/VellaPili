import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// 侧栏顶部的标识：深色圆角方块 + 上开口的白色圆弧。
///
/// 缺口朝上，跨度 60°，两端圆头。整体是纯单色，没有品牌色。
class DsLogo extends StatelessWidget {
  const DsLogo({super.key, this.size = 32, this.background, this.foreground});

  final double size;

  /// 不传就用默认近黑底；浅色主题下传白色。
  final Color? background;

  /// 不传就用固定的浅色。
  ///
  /// 不能跟主题走：底块永远是深色 #0A0A0C，深色主题下 onSurface 是近白没问题，
  /// 但浅色主题下 onSurface 是近黑 —— 黑弧画在黑块上，整个图标就变一块纯黑了。
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? const Color(0xFF0A0A0C),
        borderRadius: BorderRadius.circular(size * 0.31),
        border: Border.all(
          color: scheme.brightness == Brightness.dark
              ? const Color(0xFF2C2C32)
              : const Color(0xFFDCD1B8),
          width: 1,
        ),
      ),
      child: CustomPaint(
        painter: _ArcPainter(
          color: foreground ?? const Color(0xFFECECEF),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.344;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.094
      ..strokeCap = StrokeCap.round;

    // 缺口朝上：正上方是 -90°，缺口占 60°，
    // 所以弧从 -60° 起，顺时针扫 300°。
    const startAngle = -math.pi / 3;
    const sweepAngle = math.pi * 5 / 3;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => oldDelegate.color != color;
}
