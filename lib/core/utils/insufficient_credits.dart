import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/models/ai_credits.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

Future<void> showInsufficientCreditsSheet(
  BuildContext context,
  InsufficientCreditsError error,
) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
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
                  'Balance: ${error.balance} · Need: ${error.required}',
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
            ],
          ),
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