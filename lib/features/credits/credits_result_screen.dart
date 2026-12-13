import 'package:cadenceiq/providers/credits_provider.dart';
import 'package:cadenceiq/providers/dashboard_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/widgets/credit_coin.dart';

class CreditsResultScreen extends StatefulWidget {
  const CreditsResultScreen({
    super.key,
    required this.success,
    this.pendingSync = false,
  });

  final bool success;
  final bool pendingSync;

  @override
  State<CreditsResultScreen> createState() => _CreditsResultScreenState();
}

class _CreditsResultScreenState extends State<CreditsResultScreen> {
  bool _loading = true;
  bool _dismissed = false;

  void _dismissResult() {
    if (_dismissed || !mounted) return;
    _dismissed = true;
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
      return;
    }
    router.go(RoutePaths.credits);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (widget.success && mounted) {
      final credits = context.read<CreditsProvider>();
      final dashboard = context.read<DashboardProvider>();
      await credits.pollUntilBalanceReflectsLastPurchase();
      await dashboard.getProfile();
      if (mounted && !widget.pendingSync) {
        credits.clearLastPurchasePendingSync();
      }
    }
    if (mounted) {
      setState(() => _loading = false);
      // if (widget.success) {
      //   Future.delayed(const Duration(seconds: 2), () {
      //     if (mounted) _dismissResult();
      //   });
      // }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final credits = context.watch<CreditsProvider>();
    final pendingMessage = widget.pendingSync ||
        (widget.success && credits.lastPurchasePendingSync);

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.success ? Icons.check_circle : Icons.error_outline,
                size: 64,
                color: widget.success ? AppColors.success : AppColors.warning,
              ),
              const SizedBox(height: 16),
              Text(
                widget.success ? 'Payment successful!' : 'Payment cancelled',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              if (widget.success && !pendingMessage)
                Text.rich(
                  TextSpan(
                    style: Theme.of(context).textTheme.bodyMedium,
                    children: [
                      const TextSpan(text: 'Your balance is '),
                      creditAmountInlineSpan(
                        context: context,
                        count: credits.balance,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                )
              else
                Text(
                  widget.success
                      ? 'Payment received. Credits may take a moment to appear.'
                      : 'No charges were made.',
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _dismissResult,
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}