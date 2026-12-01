import 'package:vellapili/common/widgets/custom_arc.dart';
import 'package:vellapili/utils/extension/theme_ext.dart';
import 'package:vellapili/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

const _hoverDuration = Duration(milliseconds: 120);

class ActionItem extends StatefulWidget {
  const ActionItem({
    super.key,
    required this.icon,
    this.selectIcon,
    this.onTap,
    this.onLongPress,
    this.text,
    this.selectStatus = false,
    required this.semanticsLabel,
    this.expand = true,
    this.animation,
    this.onStartTriple,
    this.onCancelTriple,
  }) : assert(!selectStatus || selectIcon != null),
       _isThumbsUp = onStartTriple != null;

  final Icon icon;
  final Icon? selectIcon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? text;
  final bool selectStatus;
  final String semanticsLabel;
  final bool expand;
  final Animation<double>? animation;
  final VoidCallback? onStartTriple;
  final void Function([bool])? onCancelTriple;
  final bool _isThumbsUp;

  @override
  State<ActionItem> createState() => _ActionItemState();
}

class _ActionItemState extends State<ActionItem> {
  bool _hover = false;

  void _setHover(bool value) {
    if (_hover == value) return;
    setState(() => _hover = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    late final primary = !widget.expand && colorScheme.isLight
        ? colorScheme.inversePrimary
        : colorScheme.primary;

    // 颜色一律从主题取：写死 Ds.text / Ds.textMuted 是深色值，
    // 浅色模式下会变成浅底浅字
    final iconColor = widget.selectStatus
        ? primary
        : (_hover ? colorScheme.onSurface : colorScheme.onSurfaceVariant);
    final textColor = widget.selectStatus
        ? primary
        : (_hover ? colorScheme.onSurfaceVariant : colorScheme.outline);

    Widget iconWidget = _buildIcon(iconColor);

    if (widget.animation != null) {
      iconWidget = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: widget.animation!,
            builder: (context, child) => Arc(
              size: 28,
              color: primary,
              progress: -widget.animation!.value,
            ),
          ),
          iconWidget,
        ],
      );
    } else {
      iconWidget = SizedBox.square(dimension: 28, child: iconWidget);
    }

    Widget child = Material(
      type: .transparency,
      child: InkWell(
        borderRadius: const .all(.circular(8)),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        onHover: _setHover,
        onTap: widget._isThumbsUp ? null : widget.onTap,
        onLongPress: widget._isThumbsUp ? null : widget.onLongPress,
        onSecondaryTap: PlatformUtils.isMobile || widget._isThumbsUp
            ? null
            : widget.onLongPress,
        onTapDown: widget._isThumbsUp
            ? (_) => widget.onStartTriple!()
            : null,
        onTapUp: widget._isThumbsUp
            ? (_) => widget.onCancelTriple!(true)
            : null,
        onTapCancel: widget._isThumbsUp ? widget.onCancelTriple : null,
        child: widget.expand
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [iconWidget, _buildText(theme, textColor)],
              )
            : iconWidget,
      ),
    );
    return widget.expand ? Expanded(child: child) : child;
  }

  Widget _buildIcon(Color color) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: _hoverDuration,
      curve: Curves.easeOut,
      builder: (context, value, _) => Icon(
        widget.selectStatus ? widget.selectIcon!.icon! : widget.icon.icon,
        size: 19,
        color: value,
        semanticLabel: widget.semanticsLabel,
      ),
    );
  }

  Widget _buildText(ThemeData theme, Color color) {
    final hasText = widget.text != null;
    final child = Text(
      hasText ? widget.text! : '-',
      key: hasText ? ValueKey(widget.text!) : null,
      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w400),
    );
    final styled = AnimatedDefaultTextStyle(
      duration: _hoverDuration,
      curve: Curves.easeOut,
      style: TextStyle(
        color: color,
        fontSize: 10.5,
        fontWeight: FontWeight.w400,
      ),
      child: child,
    );    if (hasText) {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: styled,
      );
    }
    return styled;
  }
}
