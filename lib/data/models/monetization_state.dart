/// Local, privacy-friendly monetisation state.
///
/// Everything here lives only on the device. The permanent "Remove ads"
/// entitlement is backed by a Google Play purchase and re-checked with Play on
/// launch / restore; the rewarded ad-free pass and the interstitial frequency
/// cap are stored locally. This state is kept in its own Hive box so that
/// "Reset all data" never revokes a paid entitlement or re-shows an ad early.
class MonetizationState {
  const MonetizationState({
    this.adsRemoved = false,
    this.adFreeUntil,
    this.lastInterstitialDay,
    this.rewardedClaims = 0,
  });

  /// Permanent entitlement from the one-time Play purchase.
  final bool adsRemoved;

  /// End of the temporary ad-free pass earned by watching a rewarded video.
  final DateTime? adFreeUntil;

  /// Local day key (`yyyy-MM-dd`) of the last interstitial shown.
  final String? lastInterstitialDay;

  /// How many rewarded videos have granted a pass (diagnostics / tests).
  final int rewardedClaims;

  factory MonetizationState.initial() => const MonetizationState();

  /// True while the rewarded 24-hour pass is still active.
  bool hasActivePassAt(DateTime now) => adFreeUntil != null && adFreeUntil!.isAfter(now);

  /// True when no banner or interstitial should be shown at [now].
  bool isAdFreeAt(DateTime now) => adsRemoved || hasActivePassAt(now);

  /// Remaining time on the rewarded pass (zero when inactive).
  Duration passRemainingAt(DateTime now) {
    final until = adFreeUntil;
    if (until == null || !until.isAfter(now)) return Duration.zero;
    return until.difference(now);
  }

  MonetizationState copyWith({
    bool? adsRemoved,
    DateTime? adFreeUntil,
    bool clearAdFreeUntil = false,
    String? lastInterstitialDay,
    int? rewardedClaims,
  }) {
    return MonetizationState(
      adsRemoved: adsRemoved ?? this.adsRemoved,
      adFreeUntil: clearAdFreeUntil ? null : (adFreeUntil ?? this.adFreeUntil),
      lastInterstitialDay: lastInterstitialDay ?? this.lastInterstitialDay,
      rewardedClaims: rewardedClaims ?? this.rewardedClaims,
    );
  }

  Map<String, dynamic> toJson() => {
        'adsRemoved': adsRemoved,
        'adFreeUntil': adFreeUntil?.toIso8601String(),
        'lastInterstitialDay': lastInterstitialDay,
        'rewardedClaims': rewardedClaims,
      };

  factory MonetizationState.fromJson(Map<String, dynamic> json) {
    return MonetizationState(
      adsRemoved: json['adsRemoved'] as bool? ?? false,
      adFreeUntil: DateTime.tryParse(json['adFreeUntil'] as String? ?? ''),
      lastInterstitialDay: json['lastInterstitialDay'] as String?,
      rewardedClaims: (json['rewardedClaims'] as num?)?.toInt() ?? 0,
    );
  }
}
