class IapConstants {
  IapConstants._();

  static const String productPrefix = 'sp';

  static const String remoteConfigUrl = 'https://api2.blwsmartware.net/R231.json';

  static const Duration configTimeout = Duration(seconds: 10);

  static const List<String> coinPackIds = [
    'sp_pack_1',
    'sp_pack_2',
    'sp_pack_3',
    'sp_pack_4',
    'sp_pack_5',
    'sp_pack_6',
    'sp_pack_7',
    'sp_pack_8',
    'sp_pack_9',
    'sp_pack_10',
  ];

  static const String removeAdsProductId = 'sp_remove_ads';

  static List<String> get allProductIds => [...coinPackIds, removeAdsProductId];

  static const List<int> coinPackAmounts = [
    50, 100, 200, 350, 500, 750, 1000, 1500, 2200, 3000,
  ];

  static int coinsForProduct(String productId) {
    final index = coinPackIds.indexOf(productId);
    if (index < 0) return 0;
    return coinPackAmounts[index];
  }

  static bool isRemoveAdsProduct(String productId) => productId == removeAdsProductId;

  static const int dailyLoginReward = 10;
  static const int taskCompleteReward = 5;
  static const int maxTaskRewardsPerDay = 20;
  static const int pomodoroCompleteReward = 8;
  static const int maxPomodoroRewardsPerDay = 10;
  static const int streakReward = 15;
  static const int maxStreakRewardsPerDay = 1;
}
