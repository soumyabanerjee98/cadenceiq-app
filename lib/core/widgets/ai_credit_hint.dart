import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class AiCreditHint extends StatelessWidget {
  const AiCreditHint({super.key, required this.cost});

  final int cost;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        'Uses $cost AI credits (first generation only; cached results are free).',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondaryOf(context),
        ),
      ),
    );
  }
}