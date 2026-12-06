export type FeatureAvailabilityStatus =
  | 'upcoming'
  | 'unlockedForSupporter'
  | 'lockedDuringEarlyAccess'
  | 'unlockedForEveryone';

export type FeatureVisibilityStatus =
  | 'comingSoon'
  | 'supporterEarlyAccess'
  | 'availableNow';

export interface EarlyAccessFeatureMetadata {
  featureId: string;
  title: string;
  description: string;
  launchDateIso: string | null; // YYYY-MM-DD in UTC
  earlyAccessDurationDays: number;
  requiresSupporterDuringEarlyAccess: boolean;
}

export interface FeatureAccessEvaluation {
  featureId: string;
  availabilityStatus: FeatureAvailabilityStatus;
  visibilityStatus: FeatureVisibilityStatus;
  isAccessible: boolean;
  isEarlyAccessWindowActive: boolean;
  showFreeUnlockCountdown: boolean;
  remainingDays: number;
  remainingHours: number;
  isUnder24HoursRemaining: boolean;
  launchDateIso: string | null;
  freeUnlockDateIso: string | null;
}

export function computeFreeUnlockDateIso(
  launchDateIso: string | null,
  earlyAccessDurationDays = 90,
): string | null {
  if (!launchDateIso) return null;
  const [y, m, d] = launchDateIso.split('-').map(Number);
  const launchUtc = Date.UTC(y, m - 1, d, 0, 0, 0, 0);
  const unlockUtc = launchUtc + earlyAccessDurationDays * 86_400_000;
  const dt = new Date(unlockUtc);
  const uy = dt.getUTCFullYear();
  const um = String(dt.getUTCMonth() + 1).padStart(2, '0');
  const ud = String(dt.getUTCDate()).padStart(2, '0');
  return `${uy}-${um}-${ud}`;
}

export function evaluateFeatureAccess(params: {
  feature: EarlyAccessFeatureMetadata;
  hasSupporterEntitlement: boolean;
  nowUtcIso: string; // Full ISO timestamp or YYYY-MM-DD
}): FeatureAccessEvaluation {
  const { feature, hasSupporterEntitlement, nowUtcIso } = params;

  if (!feature.launchDateIso) {
    return {
      featureId: feature.featureId,
      availabilityStatus: 'upcoming',
      visibilityStatus: 'comingSoon',
      isAccessible: false,
      isEarlyAccessWindowActive: false,
      showFreeUnlockCountdown: false,
      remainingDays: 0,
      remainingHours: 0,
      isUnder24HoursRemaining: false,
      launchDateIso: null,
      freeUnlockDateIso: null,
    };
  }

  const [ly, lm, ld] = feature.launchDateIso.split('-').map(Number);
  const launchStartMs = Date.UTC(ly, lm - 1, ld, 0, 0, 0, 0);
  const freeUnlockDateIso = computeFreeUnlockDateIso(
    feature.launchDateIso,
    feature.earlyAccessDurationDays,
  )!;
  const [uy, um, ud] = freeUnlockDateIso.split('-').map(Number);
  const unlockStartMs = Date.UTC(uy, um - 1, ud, 0, 0, 0, 0);

  const nowDate = nowUtcIso.includes('T')
    ? new Date(nowUtcIso)
    : new Date(`${nowUtcIso}T00:00:00.000Z`);
  const nowExactMs = nowDate.getTime();
  const nowDayStartMs = Date.UTC(
    nowDate.getUTCFullYear(),
    nowDate.getUTCMonth(),
    nowDate.getUTCDate(),
    0,
    0,
    0,
    0,
  );

  // Rule A — Before launch
  if (nowDayStartMs < launchStartMs) {
    return {
      featureId: feature.featureId,
      availabilityStatus: 'upcoming',
      visibilityStatus: 'comingSoon',
      isAccessible: false,
      isEarlyAccessWindowActive: false,
      showFreeUnlockCountdown: false,
      remainingDays: 0,
      remainingHours: 0,
      isUnder24HoursRemaining: false,
      launchDateIso: feature.launchDateIso,
      freeUnlockDateIso,
    };
  }

  // Rule D — After 90 days (on or after freeUnlockDate)
  if (
    nowDayStartMs >= unlockStartMs ||
    nowExactMs >= unlockStartMs ||
    !feature.requiresSupporterDuringEarlyAccess ||
    feature.earlyAccessDurationDays <= 0
  ) {
    return {
      featureId: feature.featureId,
      availabilityStatus: 'unlockedForEveryone',
      visibilityStatus: 'availableNow',
      isAccessible: true,
      isEarlyAccessWindowActive: false,
      showFreeUnlockCountdown: false,
      remainingDays: 0,
      remainingHours: 0,
      isUnder24HoursRemaining: false,
      launchDateIso: feature.launchDateIso,
      freeUnlockDateIso,
    };
  }

  // Inside 90-day early access window (Days 0..89)
  const diffMs = Math.max(0, unlockStartMs - nowExactMs);
  const calendarDayDiff = Math.round(
    (unlockStartMs - nowDayStartMs) / 86_400_000,
  );
  const isUnder24Hours = diffMs > 0 && diffMs < 86_400_000;
  const remainingHours =
    diffMs <= 0 ? 0 : Math.min(24, Math.max(1, Math.ceil(diffMs / 3_600_000)));
  const remainingDays = Math.min(
    feature.earlyAccessDurationDays,
    Math.max(1, calendarDayDiff),
  );

  // Rule B — Supporter during early access
  if (hasSupporterEntitlement) {
    return {
      featureId: feature.featureId,
      availabilityStatus: 'unlockedForSupporter',
      visibilityStatus: 'availableNow',
      isAccessible: true,
      isEarlyAccessWindowActive: true,
      showFreeUnlockCountdown: false,
      remainingDays,
      remainingHours,
      isUnder24HoursRemaining: isUnder24Hours,
      launchDateIso: feature.launchDateIso,
      freeUnlockDateIso,
    };
  }

  // Rule C — Free user during early access
  return {
    featureId: feature.featureId,
    availabilityStatus: 'lockedDuringEarlyAccess',
    visibilityStatus: 'supporterEarlyAccess',
    isAccessible: false,
    isEarlyAccessWindowActive: true,
    showFreeUnlockCountdown: true,
    remainingDays,
    remainingHours,
    isUnder24HoursRemaining: isUnder24Hours,
    launchDateIso: feature.launchDateIso,
    freeUnlockDateIso,
  };
}

export interface SupporterPackageOffering {
  packageId: string;
  storeProductId: string;
  tier: 'monthly' | 'threeMonths' | 'sixMonths';
  title: string;
  localizedPriceString: string;
  priceUsd: number;
  monthlyEquivalentUsd: number;
  billingLabel: string;
  hasIntroFreeTrial: boolean;
  introTrialDays: number;
  isTrialEligible: boolean;
}

export function isEligibleForFreeTrialDisplay(
  pkg: SupporterPackageOffering,
): boolean {
  return (
    pkg.tier === 'monthly' &&
    pkg.hasIntroFreeTrial &&
    pkg.introTrialDays === 3 &&
    pkg.isTrialEligible
  );
}

export const SUPPORTER_OFFERINGS: SupporterPackageOffering[] = [
  {
    packageId: '$rc_monthly',
    storeProductId: 'meowoirs_supporter_monthly',
    tier: 'monthly',
    title: 'Monthly Supporter',
    localizedPriceString: '$4.99',
    priceUsd: 4.99,
    monthlyEquivalentUsd: 4.99,
    billingLabel: 'Billed monthly • Auto-renews',
    hasIntroFreeTrial: true,
    introTrialDays: 3,
    isTrialEligible: true,
  },
  {
    packageId: '$rc_three_month',
    storeProductId: 'meowoirs_supporter_3m',
    tier: 'threeMonths',
    title: '3-Month Supporter',
    localizedPriceString: '$13.50',
    priceUsd: 13.5,
    monthlyEquivalentUsd: 4.5,
    billingLabel: 'Billed every 3 months ($4.50/mo) • Auto-renews',
    hasIntroFreeTrial: false,
    introTrialDays: 0,
    isTrialEligible: false,
  },
  {
    packageId: '$rc_six_month',
    storeProductId: 'meowoirs_supporter_6m',
    tier: 'sixMonths',
    title: '6-Month Supporter',
    localizedPriceString: '$26.00',
    priceUsd: 26.0,
    monthlyEquivalentUsd: 4.33,
    billingLabel: 'Billed every 6 months ($4.33/mo) • Auto-renews',
    hasIntroFreeTrial: false,
    introTrialDays: 0,
    isTrialEligible: false,
  },
];

export interface CollageSlotRect {
  left: number;
  top: number;
  width: number;
  height: number;
  rotationDeg?: number;
}

export interface CollageTemplateSpec {
  id: string;
  name: string;
  subtitle: string;
  minPhotos: number;
  maxPhotos: number;
  aspectRatio: number;
  isPolaroidStyle?: boolean;
  isMemoryBoardStyle?: boolean;
  slots: CollageSlotRect[];
}

export const COLLAGE_TEMPLATES: CollageTemplateSpec[] = [
  {
    id: 'classic_grid',
    name: 'Classic Grid',
    subtitle: 'Balanced 2×2 timeless frame (2–4 photos)',
    minPhotos: 2,
    maxPhotos: 4,
    aspectRatio: 1,
    slots: [
      { left: 0.0, top: 0.0, width: 0.485, height: 0.485 },
      { left: 0.515, top: 0.0, width: 0.485, height: 0.485 },
      { left: 0.0, top: 0.515, width: 0.485, height: 0.485 },
      { left: 0.515, top: 0.515, width: 0.485, height: 0.485 },
    ],
  },
  {
    id: 'two_photo',
    name: 'Two-Photo Story',
    subtitle: 'Side-by-side duo composition (2 photos)',
    minPhotos: 2,
    maxPhotos: 2,
    aspectRatio: 1,
    slots: [
      { left: 0.0, top: 0.0, width: 0.485, height: 1.0 },
      { left: 0.515, top: 0.0, width: 0.485, height: 1.0 },
    ],
  },
  {
    id: 'three_photo',
    name: 'Three-Photo Mosaic',
    subtitle: 'Hero portrait with two companion moments (3 photos)',
    minPhotos: 3,
    maxPhotos: 3,
    aspectRatio: 1,
    slots: [
      { left: 0.0, top: 0.0, width: 0.56, height: 1.0 },
      { left: 0.59, top: 0.0, width: 0.41, height: 0.485 },
      { left: 0.59, top: 0.515, width: 0.41, height: 0.485 },
    ],
  },
  {
    id: 'four_photo_grid',
    name: 'Four-Photo Grid',
    subtitle: 'Editorial asymmetric 4-photo layout (4 photos)',
    minPhotos: 4,
    maxPhotos: 4,
    aspectRatio: 1,
    slots: [
      { left: 0.0, top: 0.0, width: 1.0, height: 0.52 },
      { left: 0.0, top: 0.55, width: 0.315, height: 0.45 },
      { left: 0.3425, top: 0.55, width: 0.315, height: 0.45 },
      { left: 0.685, top: 0.55, width: 0.315, height: 0.45 },
    ],
  },
  {
    id: 'five_photo',
    name: 'Five-Photo Gallery',
    subtitle: 'Two hero frames above a 3-photo strip (5 photos)',
    minPhotos: 5,
    maxPhotos: 5,
    aspectRatio: 1,
    slots: [
      { left: 0.0, top: 0.0, width: 0.485, height: 0.54 },
      { left: 0.515, top: 0.0, width: 0.485, height: 0.54 },
      { left: 0.0, top: 0.57, width: 0.315, height: 0.43 },
      { left: 0.3425, top: 0.57, width: 0.315, height: 0.43 },
      { left: 0.685, top: 0.57, width: 0.315, height: 0.43 },
    ],
  },
  {
    id: 'six_photo',
    name: 'Six-Photo Archive',
    subtitle: 'Rich 3×2 storytelling mosaic (6 photos)',
    minPhotos: 6,
    maxPhotos: 6,
    aspectRatio: 1,
    slots: [
      { left: 0.0, top: 0.0, width: 0.315, height: 0.485 },
      { left: 0.3425, top: 0.0, width: 0.315, height: 0.485 },
      { left: 0.685, top: 0.0, width: 0.315, height: 0.485 },
      { left: 0.0, top: 0.515, width: 0.315, height: 0.485 },
      { left: 0.3425, top: 0.515, width: 0.315, height: 0.485 },
      { left: 0.685, top: 0.515, width: 0.315, height: 0.485 },
    ],
  },
  {
    id: 'vertical_story',
    name: 'Vertical Story',
    subtitle: 'Full-bleed 9:16 vertical stack (2–4 photos)',
    minPhotos: 2,
    maxPhotos: 4,
    aspectRatio: 0.72,
    slots: [
      { left: 0.0, top: 0.0, width: 1.0, height: 0.42 },
      { left: 0.0, top: 0.445, width: 0.485, height: 0.265 },
      { left: 0.515, top: 0.445, width: 0.485, height: 0.265 },
      { left: 0.0, top: 0.735, width: 1.0, height: 0.265 },
    ],
  },
  {
    id: 'polaroid_inspired',
    name: 'Polaroid Keepsake',
    subtitle: 'Warm instant-film frames with generous bottom margin (2–3 photos)',
    minPhotos: 2,
    maxPhotos: 3,
    aspectRatio: 0.92,
    isPolaroidStyle: true,
    slots: [
      { left: 0.04, top: 0.04, width: 0.54, height: 0.56, rotationDeg: -2.2 },
      { left: 0.44, top: 0.16, width: 0.52, height: 0.54, rotationDeg: 2.4 },
      { left: 0.16, top: 0.46, width: 0.54, height: 0.48, rotationDeg: -1.1 },
    ],
  },
  {
    id: 'memory_board',
    name: 'Memory Board',
    subtitle: 'Curated scrapbook board with gentle angles (3–5 photos)',
    minPhotos: 3,
    maxPhotos: 5,
    aspectRatio: 1,
    isMemoryBoardStyle: true,
    slots: [
      { left: 0.03, top: 0.03, width: 0.45, height: 0.45, rotationDeg: -1.6 },
      { left: 0.52, top: 0.04, width: 0.45, height: 0.43, rotationDeg: 1.8 },
      { left: 0.26, top: 0.28, width: 0.48, height: 0.44, rotationDeg: -0.6 },
      { left: 0.04, top: 0.53, width: 0.43, height: 0.43, rotationDeg: 1.5 },
      { left: 0.53, top: 0.52, width: 0.44, height: 0.44, rotationDeg: -1.8 },
    ],
  },
];

export const COLLAGE_FEATURE_METADATA: EarlyAccessFeatureMetadata = {
  featureId: 'memory_collage',
  title: 'Memory Collage',
  description:
    'Create, edit, save, reopen, delete, and export warm keepsake collages using 2–6 photos across 9 editorial layouts.',
  launchDateIso: '2026-12-09',
  earlyAccessDurationDays: 90,
  requiresSupporterDuringEarlyAccess: true,
};
