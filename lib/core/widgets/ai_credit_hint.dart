import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/widgets/credit_coin.dart';
import 'package:material_ui/material_ui.dart';

class AiCreditHint extends StatelessWidget {
  const AiCreditHint({
    super.key,
    required this.cost,
    this.cachedGenerationHint = true,
  });

  final int cost;

  /// When true, notes that cached AI results are not charged again.
  final bool cachedGenerationHint;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: AppColors.textSecondaryOf(context),
    );
    final suffix = cachedGenerationHint
        ? ' (first generation only; cached results are free).'
        : '.';

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        runSpacing: 2,
        children: [
          Text('Uses', style: textStyle),
          CreditAmount(
            count: cost,
            style: textStyle,
            iconSize: 14,
            gap: 3,
          ),
          Text(suffix, style: textStyle),
        ],
      ),
    );
  }
}