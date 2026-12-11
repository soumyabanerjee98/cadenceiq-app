import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/utils/num_x.dart';
import 'package:cadenceiq/core/utils/responsive.dart';
import 'package:cadenceiq/core/utils/snackbar.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/cadence_app_bar.dart';
import 'package:cadenceiq/core/widgets/loading.dart';
import 'package:cadenceiq/core/widgets/primary_button.dart';
import 'package:cadenceiq/core/widgets/safe_page.dart';
import 'package:cadenceiq/models/ai_credits.dart';
import 'package:cadenceiq/providers/credits_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final credits = context.read<CreditsProvider>();
      credits.refreshBalance();
      credits.loadPacks();
      credits.loadPurchases();
    });
  }

  Future<void> _buy(String packId) async {
    final credits = context.read<CreditsProvider>();
    final ok = await credits.purchasePack(packId);
    if (!mounted) return;
    if (!ok && credits.errorMessage != null) {
      AppSnackbar.show(
        context,
        message: credits.errorMessage!,
        status: SnackbarStatus.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final credits = context.watch<CreditsProvider>();
    final padding = Responsive.horizontalPadding(context);

    return Scaffold(
      appBar: const CadenceAppBar(showBack: true, title: 'AI Credits'),
      body: SafePage(
        bottom: false,
        child: credits.isLoading && credits.packs.isEmpty
            ? const AppLoading()
            : Scrollbar(
                child: ListView(
                  padding: EdgeInsets.all(padding).copyWith(
                    bottom: BottomPadding.of(context, minimum: padding),
                  ),
                  children: [
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.auto_awesome, color: AppColors.ai),
                      title: const Text('Current balance'),
                      trailing: Text(
                        credits.balance.humanizedCount(),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.ai,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'AI features use credits. Cached results are not charged again.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Credit packs',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...credits.packs.map((pack) => _PackCard(
                    pack: pack,
                    loading: credits.isPurchasing,
                    onBuy: () => _buy(pack.id),
                  )),
                  if (credits.purchases.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Text(
                      'Purchase history',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    ...credits.purchases.map(_PurchaseTile.new),
                  ],
                ],
              ),
            ),
      ),
    );
  }
}

class _PackCard extends StatelessWidget {
  const _PackCard({
    required this.pack,
    required this.loading,
    required this.onBuy,
  });

  final CreditPack pack;
  final bool loading;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pack.label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${pack.credits.humanizedCount()} credits · ${pack.formattedPrice}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            PrimaryButton(
              label: 'Buy',
              isLoading: loading,
              onPressed: loading ? null : onBuy,
            ),
          ],
        ),
      ),
    );
  }
}

class _PurchaseTile extends StatelessWidget {
  const _PurchaseTile(this.purchase);
  final CreditPurchase purchase;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat.yMMMd().format(purchase.createdAt);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${purchase.credits.humanizedCount()} credits'),
      subtitle: Text('$date · ${purchase.status}'),
      trailing: Text(
        CreditPack(
          id: '',
          label: '',
          credits: purchase.credits,
          amountMinor: purchase.amountMinor,
          currency: purchase.currency,
        ).formattedPrice,
      ),
    );
  }
}