/// Resolution state of the user's RevenueCat `premium` entitlement for
/// centralized advertising eligibility decisions.
enum PremiumEntitlementState {
  /// Entitlement resolution has not started yet (cold start before RevenueCat
  /// initialization). Passive and rewarded ads must stay blocked.
  unknown,

  /// RevenueCat is actively initializing or hydrating initial CustomerInfo.
  /// Ads must wait rather than assuming the user is free.
  loading,

  /// RevenueCat confirmed an active `premium` entitlement. All ads are blocked.
  premium,

  /// Verified non-premium state (or RevenueCat cleanly disabled/unsupported).
  /// Existing UMP-gated free-user ad rules apply.
  free,

  /// RevenueCat initialization or initial CustomerInfo hydration failed.
  /// Fails closed for both Premium access and ad requests until recovered.
  error,
}
