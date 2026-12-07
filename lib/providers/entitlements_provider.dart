import 'package:flutter_riverpod/legacy.dart';

/// Stores the plan selected by an unauthenticated user on `/pricing` so that
/// after signing in or creating an account on `/budget`, we can automatically
/// return to `/pricing` and launch Stripe Checkout for that plan.
final pendingCheckoutPlanProvider = StateProvider<String?>((ref) => null);

class Entitlements {
  final bool hasUnlimitedBudgets;
  final bool hasQrSharing;
  final bool hasUnlimitedDevices;
  final bool hasAdvancedReports;

  const Entitlements({
    this.hasUnlimitedBudgets = false,
    this.hasQrSharing = false,
    this.hasUnlimitedDevices = false,
    this.hasAdvancedReports = false,
  });

  const Entitlements.free()
      : hasUnlimitedBudgets = false,
        hasQrSharing = false,
        hasUnlimitedDevices = false,
        hasAdvancedReports = false;

  const Entitlements.pro()
      : hasUnlimitedBudgets = true,
        hasQrSharing = true,
        hasUnlimitedDevices = true,
        hasAdvancedReports = true;

  bool get isPro =>
      hasUnlimitedBudgets &&
      hasQrSharing &&
      hasUnlimitedDevices &&
      hasAdvancedReports;

  Entitlements copyWith({
    bool? hasUnlimitedBudgets,
    bool? hasQrSharing,
    bool? hasUnlimitedDevices,
    bool? hasAdvancedReports,
  }) {
    return Entitlements(
      hasUnlimitedBudgets: hasUnlimitedBudgets ?? this.hasUnlimitedBudgets,
      hasQrSharing: hasQrSharing ?? this.hasQrSharing,
      hasUnlimitedDevices: hasUnlimitedDevices ?? this.hasUnlimitedDevices,
      hasAdvancedReports: hasAdvancedReports ?? this.hasAdvancedReports,
    );
  }
}

class EntitlementsNotifier extends StateNotifier<Entitlements> {
  EntitlementsNotifier([super.initialState = const Entitlements.free()]);

  void unlockProSession() {
    state = const Entitlements.pro();
  }

  void resetToFree() {
    state = const Entitlements.free();
  }
}

final entitlementsProvider =
    StateNotifierProvider<EntitlementsNotifier, Entitlements>(
  (ref) => EntitlementsNotifier(),
);
