// 改版用的 ColorScheme。替换掉动态取色，固定成设计稿那套灰阶。
//
// 接入方式：在 ThemeUtils.getThemeData 里调用
//   final scheme = isDark ? DsScheme.dark : DsScheme.light;
// 并让 Pref.dynamicColor 为 false 时优先用这里，而不是 DynamicColor。

import 'package:material_ui/material_ui.dart';
import 'package:vellapili/common/design_tokens.dart';

abstract final class DsScheme {
  static const dark = ColorScheme(
    brightness: Brightness.dark,

    // 主色：强调色只占很小一块，大面积用的是 surface 系
    primary: Ds.accent,
    // 白底上的字必须是深的，否则按钮上的文字会看不见
    onPrimary: Ds.bg,
    primaryContainer: Ds.surfaceHigher,
    onPrimaryContainer: Ds.text,

    secondary: Ds.textMuted,
    onSecondary: Ds.bg,
    secondaryContainer: Ds.surfaceHigh,
    onSecondaryContainer: Ds.text,

    tertiary: Ds.textDim,
    onTertiary: Ds.bg,
    tertiaryContainer: Ds.surfaceHigh,
    onTertiaryContainer: Ds.text,

    error: Ds.danger,
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFF3B1A1C),
    onErrorContainer: Color(0xFFF3C6C7),

    // 背景三层：底层、卡片、浮层
    surface: Ds.bg,
    onSurface: Ds.text,
    surfaceDim: Ds.bg,
    surfaceBright: Ds.surfaceHigh,
    surfaceContainerLowest: Ds.bg,
    surfaceContainerLow: Ds.surface,
    surfaceContainer: Ds.surface,
    surfaceContainerHigh: Ds.surfaceHigh,
    surfaceContainerHighest: Ds.surfaceHigher,

    onSurfaceVariant: Ds.textMuted,
    outline: Ds.textMuted,
    outlineVariant: Ds.border,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Ds.text,
    onInverseSurface: Ds.bg,
    inversePrimary: Ds.accent,
  );

  static const light = ColorScheme(
    brightness: Brightness.light,

    // 浅色主题下铂金不可用，主色退成深金，保持对比度
    primary: Ds.accentLight,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Ds.surfaceHighLight,
    onPrimaryContainer: Ds.textLight,

    secondary: Ds.textMutedLight,
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Ds.surfaceHighLight,
    onSecondaryContainer: Ds.textLight,

    tertiary: Ds.textMutedLight,
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Ds.surfaceHighLight,
    onTertiaryContainer: Ds.textLight,

    error: Ds.danger,
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFBE4E4),
    onErrorContainer: Color(0xFF7A1F22),

    surface: Ds.bgLight,
    onSurface: Ds.textLight,
    surfaceDim: Ds.bgLight,
    // 浅色下不要纯白：最亮一档也带暖调，否则列表和评论会出现刺眼的白块
    surfaceBright: Color(0xFFFCF7EA),
    surfaceContainerLowest: Color(0xFFFCF7EA),
    surfaceContainerLow: Ds.surfaceLight,
    surfaceContainer: Ds.surfaceLight,
    surfaceContainerHigh: Ds.surfaceHighLight,
    surfaceContainerHighest: Ds.surfaceHighLight,

    onSurfaceVariant: Ds.textMutedLight,
    outline: Ds.textMutedLight,
    outlineVariant: Ds.borderLight,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Ds.textLight,
    // 这个值在本项目里被当成「小面积底色」到处用（楼中楼框、骨架屏、chip…），
    // 浅色下不能是纯白，否则一片白块；给成比页面深一档的米黄
    onInverseSurface: Ds.surfaceLight,
    inversePrimary: Ds.accent,
  );
}
