import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/utils/num_x.dart';
import 'package:cadenceiq/core/utils/responsive.dart';
import 'package:cadenceiq/core/utils/snackbar.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/cadence_app_bar.dart';
import 'package:cadenceiq/core/widgets/loading.dart';
import 'package:cadenceiq/core/widgets/primary_button.dart';
import 'package:cadenceiq/core/widgets/safe_page.dart';
import 'package:cadenceiq/models/credits.dart';
import 'package:cadenceiq/providers/credits_provider.dart';
import 'package:cadenceiq/providers/dashboard_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  String? _selectedPackId;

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

  String? _resolvedSelectedPackId(List<CreditPack> packs) {
    if (packs.isEmpty) return null;
    if (_selectedPackId != null &&
        packs.any((pack) => pack.id == _selectedPackId)) {
      return _selectedPackId;
    }
    return packs.first.id;
  }

  Future<void> _buySelected() async {
    final credits = context.read<CreditsProvider>();
    final packId = _resolvedSelectedPackId(credits.packs);
    if (packId == null) return;

    final email =
        context.read<DashboardProvider>().user?.email ?? '';
    final ok = await credits.purchasePack(packId, prefillEmail: email);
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
    final selectedPackId = _resolvedSelectedPackId(credits.packs);
    final hasPacks = credits.packs.isNotEmpty;

    return Scaffold(
      appBar: const CadenceAppBar(showBack: true, title: 'Credits'),
      bottomNavigationBar: hasPacks
          ? SafeArea(
              minimum: EdgeInsets.fromLTRB(padding, 8, padding, 16),
              child: PrimaryButton(
                label: 'Continue to payment',
                icon: Icons.shopping_cart_outlined,
                ai: true,
                isLoading: credits.isPurchasing,
                onPressed:
                    credits.isPurchasing || selectedPackId == null
                        ? null
                        : _buySelected,
              ),
            )
          : null,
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
                      'Goal creation and AI features use credits. '
                      'Cached AI results are not charged again.',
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
                    if (credits.packs.isEmpty)
                      Text(
                        'No packs available right now.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondaryOf(context),
                        ),
                      )
                    else
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < credits.packs.length; i++) ...[
                              if (i > 0) SizedBox(width: padding / 2),
                              Expanded(
                                child: _PackColumnCard(
                                  pack: credits.packs[i],
                                  selected:
                                      credits.packs[i].id == selectedPackId,
                                  onTap: () {
                                    setState(
                                      () => _selectedPackId =
                                          credits.packs[i].id,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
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

class _PackColumnCard extends StatelessWidget {
  const _PackColumnCard({
    required this.pack,
    required this.selected,
    required this.onTap,
  });

  final CreditPack pack;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? AppColors.ai : AppColors.borderOf(context);
    final borderWidth = selected ? 2.0 : 1.0;
    final background = selected
        ? AppColors.ai.withValues(alpha: 0.08)
        : Theme.of(context).cardColor;

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                pack.label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                pack.credits.humanizedCount(),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.ai : null,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                'credits',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondaryOf(context),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                pack.formattedPrice,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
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