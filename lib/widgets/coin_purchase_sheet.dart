import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/iap_constants.dart';
import '../core/services/iap_config_service.dart';
import '../providers/shop_provider.dart';
import 'app_toast.dart';
import 'home_style.dart';

class CoinPurchaseSheet {
  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _CoinPurchaseSheet(),
    );
  }
}

class _CoinPurchaseSheet extends StatefulWidget {
  const _CoinPurchaseSheet();

  @override
  State<_CoinPurchaseSheet> createState() => _CoinPurchaseSheetState();
}

class _CoinPurchaseSheetState extends State<_CoinPurchaseSheet> {
  bool _closedAfterPurchase = false;

  void _maybeCloseAfterPurchase(ShopProvider shop) {
    if (_closedAfterPurchase || !mounted) return;
    if (shop.isPurchasing || shop.lastMessage != 'coinsAdded') return;

    _closedAfterPurchase = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      shop.clearLastMessage();
      Navigator.of(context).pop();
    });
  }

  String? _statusLine(BuildContext context, ShopProvider shop) {
    if (shop.isBillingDisabled) return AppStrings.t(context, 'billingDisabledShop');
    if (shop.configStatus == IapConfigStatus.timeout) return AppStrings.t(context, 'configTimeout');
    if (shop.configStatus == IapConfigStatus.networkError) return AppStrings.t(context, 'configNetworkError');
    if (!shop.isBillingDisabled && !shop.billing.isAvailable) {
      return AppStrings.t(context, 'billingUnavailable');
    }
    if (!shop.isBillingDisabled && shop.billing.isAvailable && shop.billing.products.isEmpty) {
      return AppStrings.t(context, 'productsNotFound');
    }
    return null;
  }

  List<({ProductDetails? product, int index})> _packItems(ShopProvider shop) {
    final products = shop.billing.products;
    if (products.isNotEmpty) {
      return [for (var i = 0; i < products.length; i++) (product: products[i], index: i)];
    }
    return [
      for (var i = 0; i < IapConstants.coinPackIds.length; i++) (product: null, index: i),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    _maybeCloseAfterPurchase(shop);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusLine = _statusLine(context, shop);
    final packs = _packItems(shop);
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.38;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: HomeStyle.softShadow,
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 8, MediaQuery.viewInsetsOf(context).bottom + 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.textMuted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.cardYellow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.star_rounded, color: AppColors.textPrimary, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.t(context, 'buyCoins'),
                          style: HomeStyle.cardTitle.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          AppStrings.t(context, 'yourCoins', {'count': shop.coins.toString()}),
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              if (statusLine != null) ...[
                const SizedBox(height: 8),
                Text(
                  statusLine,
                  style: TextStyle(color: AppColors.warning, fontSize: 11, height: 1.3),
                ),
              ],
              if (shop.isPurchasing) ...[
                const SizedBox(height: 20),
                const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    AppStrings.t(context, 'processingPurchase'),
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxListHeight),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: packs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (ctx, i) {
                      final item = packs[i];
                      return _PackTile(
                        product: item.product,
                        index: item.index,
                        placeholderCoins: item.product == null ? IapConstants.coinPackAmounts[item.index] : null,
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PackTile extends StatelessWidget {
  final ProductDetails? product;
  final int index;
  final int? placeholderCoins;

  const _PackTile({
    required this.product,
    required this.index,
    this.placeholderCoins,
  });

  @override
  Widget build(BuildContext context) {
    final shop = context.read<ShopProvider>();
    final packNum = index + 1;
    final coins = product != null
        ? IapConstants.coinsForProduct(product!.id)
        : (placeholderCoins ?? 0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPopular = packNum == 5;
    final disabled = shop.isBillingDisabled || product == null;
    final priceLabel = product?.price ?? '—';

    return Material(
      color: isDark ? AppColors.darkBackground : AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: (shop.isPurchasing || disabled) ? null : () => _buy(context, shop),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.cardYellow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.star_rounded, color: AppColors.textPrimary, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${AppStrings.t(context, 'coinPack', {'num': packNum.toString()})} · ${AppStrings.t(context, 'coinAmount', {'count': coins.toString()})}',
                  style: HomeStyle.cardTitle.copyWith(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isPopular) ...[
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.cardPink,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    AppStrings.t(context, 'popularPack'),
                    style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
              Material(
                color: disabled ? AppColors.divider : AppColors.cardYellow,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: (shop.isPurchasing || disabled) ? null : () => _buy(context, shop),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Text(
                      priceLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        color: disabled ? AppColors.textMuted : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _buy(BuildContext context, ShopProvider shop) async {
    if (product == null) return;
    final ok = await shop.buyCoinPack(product!);
    if (!context.mounted) return;
    if (ok) {
      AppToast.show(context, title: AppStrings.t(context, 'openingBilling'));
    } else if (shop.lastMessage != null) {
      AppToast.show(context, title: AppStrings.t(context, shop.lastMessage!));
    }
  }
}
