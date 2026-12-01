import 'dart:math' as math;

import 'package:vellapili/utils/storage_pref.dart';
import 'package:collection/collection.dart';
import 'package:flutter/rendering.dart' show Offset, Size;
import 'package:nativeapi/nativeapi.dart' as nativeapi;
import 'package:screen_retriever/screen_retriever.dart';

const _displayManager = nativeapi.DisplayManager.instance;

nativeapi.Rectangle calcWindowBounds() {
  final windowSize = Pref.windowSize;
  final offset = calcWindowPosition(windowSize);
  return nativeapi.Rectangle(
    x: offset.dx,
    y: offset.dy,
    width: windowSize.width,
    height: windowSize.height,
  );
}

Offset calcWindowPosition(Size windowSize) {
  final displays = _displayManager.getAll();
  final cursorPosition = _displayManager.getCursorPosition().toOffset();

  // 优先用主显示器来居中：按鼠标所在屏算是原来的逻辑，
  // 但多显示器 + 缩放时容易算到屏幕外（比如 x=2921, y=-542）
  final currentDisplay =
      _displayManager.getPrimary() ??
      displays.firstWhereOrNull(
        (display) => (display.position.toOffset() & display.size.toSize())
            .contains(cursorPosition),
      );

  if (currentDisplay == null) return const Offset(80, 80);

  final workArea = currentDisplay.workArea.toRect();
  if (workArea.width <= 0 || workArea.height <= 0) return const Offset(80, 80);

  final double visibleWidth = workArea.width;
  final double visibleHeight = workArea.height;

  final double visibleStartX = workArea.left;
  final double visibleStartY = workArea.top;

  final windowPosition = Pref.windowPosition;
  if (windowPosition != null) {
    try {
      final dx = windowPosition[0];
      final dy = windowPosition[1];
      if (dx >= visibleStartX &&
          dy >= visibleStartY &&
          dx < (visibleWidth - 30) &&
          dy < (visibleHeight - 30)) {
        return Offset(dx, dy);
      }
    } catch (_) {}
  }

  // 居中，但要夹回工作区内：多显示器/非 100% 缩放下，
  // 直接把「屏幕中心 - 窗口一半」当坐标会算出屏幕外的位置
  final maxX = math.max(visibleStartX, visibleStartX + visibleWidth - windowSize.width);
  final maxY = math.max(visibleStartY, visibleStartY + visibleHeight - windowSize.height);
  return Offset(
    (visibleStartX + (visibleWidth / 2) - (windowSize.width / 2)).clamp(
      visibleStartX,
      maxX,
    ),
    (visibleStartY + ((visibleHeight / 2) - (windowSize.height / 2))).clamp(
      visibleStartY,
      maxY,
    ),
  );
}
