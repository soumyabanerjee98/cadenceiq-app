import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/utils/num_x.dart';
import 'package:material_ui/material_ui.dart';

abstract final class CreditCoin {
  static const IconData icon = Icons.token;
}

class CreditCoinIcon extends StatelessWidget {
  const CreditCoinIcon({
    super.key,
    this.size = 18,
    this.color = AppColors.credits,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Icon(CreditCoin.icon, size: size, color: color);
  }
}

class CreditAmount extends StatelessWidget {
  const CreditAmount({
    super.key,
    required this.count,
    this.style,
    this.iconSize = 18,
    this.gap = 4,
    this.tintAmount = true,
    this.iconColor = AppColors.credits,
  });

  final num count;
  final TextStyle? style;
  final double iconSize;
  final double gap;
  final bool tintAmount;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final baseStyle =
        style ??
        Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    final amountStyle = baseStyle?.copyWith(
      color: tintAmount ? AppColors.credits : baseStyle.color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Semantics(
      label: '${count.humanizedCount()} credits',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(count.humanizedCount(), style: amountStyle),
          SizedBox(width: gap),
          CreditCoinIcon(size: iconSize, color: iconColor),
        ],
      ),
    );
  }
}

/// Inline credit amount for [Text.rich] (number + coin).
WidgetSpan creditAmountInlineSpan({
  required BuildContext context,
  required num count,
  TextStyle? style,
  double iconSize = 16,
  double gap = 3,
  bool tintAmount = true,
  Color iconColor = AppColors.credits,
}) {
  return WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: Padding(
      padding: const EdgeInsets.only(right: 1),
      child: CreditAmount(
        count: count,
        style: style,
        iconSize: iconSize,
        gap: gap,
        tintAmount: tintAmount,
        iconColor: iconColor,
      ),
    ),
  );
}
