import 'package:flutter/material.dart';

import 'config.dart';

/// 可嵌入弹窗、浮层或页面的通用提示视图。
///
/// 面板只呈现内容和操作。宿主负责弹出、关闭以及保存复选项状态。
class TolyPromptPanel extends StatelessWidget {
  const TolyPromptPanel({
    super.key,
    required this.title,
    required this.primaryAction,
    this.description,
    this.icon,
    this.secondaryAction,
    this.option,
    this.style = const TolyPromptPanelStyle(),
  });

  /// 与图标同行展示的标题。
  final String title;

  /// 可选的说明，支持换行。
  final String? description;

  /// 可选图标，使用面板提供的图标主题。
  final Widget? icon;

  /// 面板的主要操作。
  final TolyPromptAction primaryAction;

  /// 可选的次要操作，省略时主操作占整行。
  final TolyPromptAction? secondaryAction;

  /// 可选的受控复选项。
  final TolyPromptOption? option;

  /// 由宿主覆盖颜色、字号和间距的配置。
  final TolyPromptPanelStyle style;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final Color accent = style.accentColor ?? scheme.primary;
    final Color accentInk =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.light
            ? const Color(0xFF111926)
            : Colors.white;
    final Color bodyColor =
        dark ? const Color(0xFFC5D0E0) : const Color(0xFF4B5B70);
    final String? copy = description;
    final TolyPromptOption? currentOption = option;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: style.maxWidth),
      child: SizedBox(
        width: style.maxWidth,
        child: Material(
          color: dark ? const Color(0xFF222D3F) : Colors.white,
          elevation: 8,
          shadowColor: const Color(0x380E1C38),
          borderRadius: BorderRadius.circular(23),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(accent, scheme.onSurface, dark),
                if (copy != null && copy.isNotEmpty) ...[
                  SizedBox(height: style.verticalGap),
                  Text(
                    copy,
                    style: TextStyle(
                      color: bodyColor,
                      fontSize: style.descriptionFontSize,
                      height: 1.56,
                    ),
                  ),
                ],
                if (currentOption != null) ...[
                  SizedBox(height: style.verticalGap * .55),
                  _PromptCheckbox(
                    option: currentOption,
                    accent: accent,
                    accentInk: accentInk,
                    labelColor: bodyColor,
                  ),
                ],
                SizedBox(
                    height: currentOption == null
                        ? style.verticalGap
                        : style.verticalGap * .7),
                _PromptActions(
                  primary: primaryAction,
                  secondary: secondaryAction,
                  accent: accent,
                  accentInk: accentInk,
                  dark: dark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color accent, Color titleColor, bool dark) => Row(
        children: [
          if (icon case final Widget promptIcon) ...[
            Container(
              width: 43,
              height: 43,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: dark ? .22 : .10),
                borderRadius: BorderRadius.circular(13),
              ),
              child: IconTheme(
                data: IconThemeData(size: 23, color: accent),
                child: ExcludeSemantics(child: promptIcon),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 21,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      );
}

class _PromptCheckbox extends StatelessWidget {
  const _PromptCheckbox({
    required this.option,
    required this.accent,
    required this.accentInk,
    required this.labelColor,
  });

  /// 宿主传入的复选项状态。
  final TolyPromptOption option;

  /// 复选框勾选态背景。
  final Color accent;

  /// 勾选图案颜色。
  final Color accentInk;

  /// 复选项文字颜色。
  final Color labelColor;

  void _changeOption(bool? checked) {
    if (checked != null) option.onChanged?.call(checked);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
      ),
      child: ListTileTheme(
        data: const ListTileThemeData(
          minLeadingWidth: 24,
          horizontalTitleGap: 6,
          minTileHeight: 44,
          minVerticalPadding: 0,
        ),
        child: CheckboxListTile(
          value: option.checked,
          onChanged: option.onChanged == null ? null : _changeOption,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          activeColor: accent,
          checkColor: accentInk,
          overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          checkboxShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          title: Text(
            option.label,
            style: TextStyle(color: labelColor, fontSize: 14, height: 1.45),
          ),
        ),
      ),
    );
  }
}

class _PromptActions extends StatelessWidget {
  const _PromptActions({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.accentInk,
    required this.dark,
  });

  /// 强调操作。
  final TolyPromptAction primary;

  /// 次要操作，没有配置时只显示主要按钮。
  final TolyPromptAction? secondary;

  /// 强调按钮背景。
  final Color accent;

  /// 强调按钮文字颜色。
  final Color accentInk;

  /// 面板是否处于深色模式。
  final bool dark;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _buildActions);

  Widget _buildActions(BuildContext context, BoxConstraints constraints) {
    final Widget primaryButton = _button(primary, accent, accentInk);
    final TolyPromptAction? secondAction = secondary;
    if (secondAction == null) return primaryButton;

    final Widget secondaryButton = _button(
      secondAction,
      dark ? const Color(0xFF36445A) : const Color(0xFFEEF2F7),
      dark ? const Color(0xFFD5DEEC) : const Color(0xFF425474),
    );
    if (constraints.maxWidth < 235 ||
        MediaQuery.textScalerOf(context).scale(14) > 19) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [secondaryButton, const SizedBox(height: 8), primaryButton],
      );
    }
    return Row(
      children: [
        Expanded(child: secondaryButton),
        const SizedBox(width: 10),
        Expanded(child: primaryButton),
      ],
    );
  }

  Widget _button(TolyPromptAction action, Color background, Color foreground) =>
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ).copyWith(splashFactory: NoSplash.splashFactory),
        onPressed: action.onPressed,
        child: Text(action.label, textAlign: TextAlign.center),
      );
}
