// VellaPili 设计令牌
//
// 这套值来自改版视觉稿：深灰克制风，去掉彩色的品牌色，
// 一个强调色只出现在必要的地方。
//
// 用法：颜色一律从这里取，不要在页面里写死 Color(0x...)；
// 间距和圆角同理，避免同一个值在十个文件里出现十次。

import 'package:material_ui/material_ui.dart';

abstract final class Ds {
  // ── 色板（深色） ────────────────────────────────────────────
  // 背景不用纯黑，纯黑在 OLED 上会和内容边界糊在一起；
  // 正文不用纯白，纯白在深底上刺眼。
  static const bg = Color(0xFF0E0E10);
  static const surface = Color(0xFF17171A);
  static const surfaceHigh = Color(0xFF1F1F24);
  static const surfaceHigher = Color(0xFF26262B);
  static const border = Color(0xFF26262B);
  static const borderStrong = Color(0xFF33333A);

  static const text = Color(0xFFECECEF);
  static const textMuted = Color(0xFF8B8B94);
  static const textDim = Color(0xFF686870);

  /// 强调色：铂金色，专门给「需要高亮的字体」用。
  /// 偏冷的一点点暖金 —— 压在近黑底上不会发黄，也不像纯白那样和正文抢层级。
  static const accent = Color(0xFFE8E0CE);

  /// 浅色主题下的同色强调：铂金在米黄底上几乎看不见，退成深金。
  /// #7A6224 对 #FAF5E9 的对比度约 4.6:1，13px 的字也压得住。
  static const accentLight = Color(0xFF7A6224);

  // ── 色板（浅色） ────────────────────────────────────────────
  // 页面/评论区是**浅米黄**，里面的卡片和回复框反而要**深一档**，
  // 靠明度差把「块」从底上拎出来，而不是靠纯白。
  static const bgLight = Color(0xFFF8F2E2); // 页面底：浅米黄
  static const surfaceLight = Color(0xFFEDE2C7); // 卡片/回复框：深米黄
  static const surfaceHighLight = Color(0xFFE6D9BC); // 悬浮/选中块：再深一档
  static const borderLight = Color(0xFFDBD0B2);
  static const textLight = Color(0xFF1F1B14); // 暖近黑
  static const textMutedLight = Color(0xFF6E6455);

  // ── 字阶 ────────────────────────────────────────────────────
  // 只用三档字重：400 正文、500 强调、600 标题。
  // 不出现 300（细体在深底上会断笔画）和 700 以上（糊成一团）。
  static const fontRegular = FontWeight.w400;
  static const fontMedium = FontWeight.w500;
  static const fontSemibold = FontWeight.w600;

  static const textPageTitle = TextStyle(fontSize: 28, fontWeight: fontSemibold, height: 1.25);
  static const textSectionTitle = TextStyle(fontSize: 18, fontWeight: fontSemibold, height: 1.3);
  static const textCardTitle = TextStyle(fontSize: 15, fontWeight: fontMedium, height: 1.4);
  static const textBody = TextStyle(fontSize: 13, fontWeight: fontRegular, height: 1.5);
  static const textMeta = TextStyle(fontSize: 12, fontWeight: fontRegular, height: 1.4);
  static const textCaption = TextStyle(fontSize: 11, fontWeight: fontRegular, height: 1.3);

  // ── 圆角 ────────────────────────────────────────────────────
  static const radiusXs = 6.0;   // 时长角标、小标签
  static const radiusSm = 12.0;  // 输入框内的元素
  static const radiusMd = 16.0;  // 卡片、封面
  static const radiusLg = 20.0;  // 面板、对话框
  static const radiusXl = 24.0;  // 大面板、浮层
  static const radiusFull = 999.0; // 胶囊按钮

  // ── 间距 ────────────────────────────────────────────────────
  // 8 的倍数，只有 4 和 6 是例外（图标内间隙、图标与文字）。
  static const space1 = 4.0;
  static const space2 = 8.0;
  static const space3 = 12.0;
  static const space4 = 16.0;
  static const space6 = 24.0;
  static const space8 = 32.0;
  static const space12 = 48.0;

  // ── 布局 ────────────────────────────────────────────────────
  static const sidebarWidth = 64.0;

  /// 侧栏每个导航项占的高度（44 的方块 + 上下各 8 的间隙）
  static const railItemExtent = 68.0;

  /// 选中块的边长
  static const railItemSize = 44.0;

  static const topBarHeight = 64.0;
  static const pagePadding = 40.0;
  static const gridGap = 32.0;
  static const cardWidth = 330.0;
  static const detailPanelWidth = 360.0;

  // ── 动效 ────────────────────────────────────────────────────
  // 只有淡入和位移两种，时长 120ms。不做弹跳，不做缩放。
  static const motionFast = Duration(milliseconds: 120);
  static const motionBase = Duration(milliseconds: 200);
  static const curveDefault = Curves.easeOutCubic;

  // ── 描边 ────────────────────────────────────────────────────
  // 改版后不用投影，所有分隔都用 1px 描边。
  static BorderSide get sideBorder => const BorderSide(color: border, width: 1);
  static BoxDecoration panel({bool dark = true}) => BoxDecoration(
        color: dark ? surface : surfaceLight,
        borderRadius: BorderRadius.circular(radiusLg),
        border: Border.all(color: dark ? border : borderLight, width: 1),
      );

  // ── 语义色 ──────────────────────────────────────────────────
  static const danger = Color(0xFFE5484D);
  static const success = Color(0xFF30A46C);
  static const warning = Color(0xFFF5A623);
}
