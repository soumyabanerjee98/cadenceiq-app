import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/utils/num_x.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/spring_bottom_sheet.dart';
import 'package:cadenceiq/models/ai_credits.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

Future<void> showInsufficientCreditsSheet(
  BuildContext context,
  InsufficientCreditsError error,
) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await showSpringBottomSheet<void>(
    context: context,
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Not enough AI credits',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              error.message,
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            if (error.required > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Balance: ${error.balance.humanizedCount()} · Need: ${error.required.humanizedCount()}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.push(RoutePaths.credits);
              },
              child: const Text('Buy credits'),
            ),
            const BottomPadding(),
          ],
        ),
      );
    },
  );
}

void applyAiCreditBalanceFromResponse(
  dynamic response,
  void Function(int balance) onBalance,
) {
  if (response is Map<String, dynamic>) {
    final balance = response['aiCreditBalance'];
    if (balance is num) {
      onBalance(balance.toInt());
    }
  }
}