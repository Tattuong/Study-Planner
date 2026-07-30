import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shop_coin_event.dart';
import '../providers/shop_provider.dart';
import 'coin_notification.dart';

/// Shows a toast whenever the user earns stars from any source.
class CoinRewardListener extends StatefulWidget {
  final Widget child;

  const CoinRewardListener({super.key, required this.child});

  @override
  State<CoinRewardListener> createState() => _CoinRewardListenerState();
}

class _CoinRewardListenerState extends State<CoinRewardListener> {
  ShopCoinEvent? _lastHandledEvent;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final event = shop.lastCoinEvent;

    if (event != null && event != _lastHandledEvent) {
      _lastHandledEvent = event;
      final balance = shop.coins;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        shop.clearCoinEvent();
        CoinNotification.show(
          context: context,
          event: event,
          balance: balance,
        );
      });
    }

    return widget.child;
  }
}
