import 'package:vellapili/models/common/enum_with_label.dart';
import 'package:vellapili/pages/dynamics/view.dart';
import 'package:vellapili/pages/home/view.dart';
import 'package:vellapili/pages/mine/view.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum NavigationBarType implements EnumWithLabel {
  home(
    '首页',
    Icon(LucideIcons.house),
    Icon(LucideIcons.house),
    HomePage(),
  ),
  dynamics(
    '动态',
    Icon(LucideIcons.activity),
    Icon(LucideIcons.activity),
    DynamicsPage(),
  ),
  mine(
    '我的',
    Icon(LucideIcons.user),
    Icon(LucideIcons.user),
    MinePage(),
  ),
  ;

  @override
  final String label;
  final Icon icon;
  final Icon selectIcon;
  final Widget page;

  const NavigationBarType(this.label, this.icon, this.selectIcon, this.page);
}
