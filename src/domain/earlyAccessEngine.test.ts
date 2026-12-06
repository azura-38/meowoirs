import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import {
  COLLAGE_FEATURE_METADATA,
  COLLAGE_TEMPLATES,
  SUPPORTER_OFFERINGS,
  computeFreeUnlockDateIso,
  evaluateFeatureAccess,
  isEligibleForFreeTrialDisplay,
} from './earlyAccessEngine.ts';

describe('MEOWOIRS 90-Day Early-Access Engine & Supporter Pack Unit Tests', () => {
  it('computes exact 90-day unlock date: 2026-12-09 + 90 days = 2027-03-09', () => {
    const unlockIso = computeFreeUnlockDateIso('2026-12-09', 90);
    assert.equal(unlockIso, '2027-03-09');
  });

  it('Rule A: Before launch (2026-12-05), feature is Coming Soon and not accessible to anyone', () => {
    const freeEval = evaluateFeatureAccess({
      feature: COLLAGE_FEATURE_METADATA,
      hasSupporterEntitlement: false,
      nowUtcIso: '2026-12-05',
    });
    const supporterEval = evaluateFeatureAccess({
      feature: COLLAGE_FEATURE_METADATA,
      hasSupporterEntitlement: true,
      nowUtcIso: '2026-12-05',
    });

    assert.equal(freeEval.isAccessible, false);
    assert.equal(supporterEval.isAccessible, false);
    assert.equal(freeEval.visibilityStatus, 'comingSoon');
    assert.equal(freeEval.showFreeUnlockCountdown, false);
  });

  it('Rules B & C: On Launch Day 0 (2026-12-09), Supporter has immediate access and Free user sees 90-day countdown', () => {
    const supporterEval = evaluateFeatureAccess({
      feature: COLLAGE_FEATURE_METADATA,
      hasSupporterEntitlement: true,
      nowUtcIso: '2026-12-09T00:00:00.000Z',
    });
    const freeEval = evaluateFeatureAccess({
      feature: COLLAGE_FEATURE_METADATA,
      hasSupporterEntitlement: false,
      nowUtcIso: '2026-12-09T00:00:00.000Z',
    });

    assert.equal(supporterEval.isAccessible, true);
    assert.equal(supporterEval.availabilityStatus, 'unlockedForSupporter');
    assert.equal(supporterEval.visibilityStatus, 'availableNow');
    assert.equal(supporterEval.showFreeUnlockCountdown, false);

    assert.equal(freeEval.isAccessible, false);
    assert.equal(freeEval.availabilityStatus, 'lockedDuringEarlyAccess');
    assert.equal(freeEval.visibilityStatus, 'supporterEarlyAccess');
    assert.equal(freeEval.remainingDays, 90);
    assert.equal(freeEval.showFreeUnlockCountdown, true);
  });

  it('Rule C: Day 1 (89d), Day 45 (45d), Day 89 (1d), and <24h remaining (6 hours)', () => {
    const day1 = evaluateFeatureAccess({
      feature: COLLAGE_FEATURE_METADATA,
      hasSupporterEntitlement: false,
      nowUtcIso: '2026-12-10',
    });
    assert.equal(day1.remainingDays, 89);

    const day45 = evaluateFeatureAccess({
      feature: COLLAGE_FEATURE_METADATA,
      hasSupporterEntitlement: false,
      nowUtcIso: '2027-01-23',
    });
    assert.equal(day45.remainingDays, 45);

    const day89 = evaluateFeatureAccess({
      feature: COLLAGE_FEATURE_METADATA,
      hasSupporterEntitlement: false,
      nowUtcIso: '2027-03-08T00:00:00.000Z',
    });
    assert.equal(day89.remainingDays, 1);

    const last6h = evaluateFeatureAccess({
      feature: COLLAGE_FEATURE_METADATA,
      hasSupporterEntitlement: false,
      nowUtcIso: '2027-03-08T18:00:00.000Z',
    });
    assert.equal(last6h.isUnder24HoursRemaining, true);
    assert.equal(last6h.remainingHours, 6);
  });

  it('Rule D: Day 90 (2027-03-09) and Day 91+ unlock permanently for all users with 0 countdown', () => {
    for (const dateIso of ['2027-03-09', '2027-03-10', '2027-06-01']) {
      const freeEval = evaluateFeatureAccess({
        feature: COLLAGE_FEATURE_METADATA,
        hasSupporterEntitlement: false,
        nowUtcIso: dateIso,
      });
      assert.equal(freeEval.isAccessible, true);
      assert.equal(freeEval.availabilityStatus, 'unlockedForEveryone');
      assert.equal(freeEval.visibilityStatus, 'availableNow');
      assert.equal(freeEval.remainingDays, 0);
      assert.equal(freeEval.showFreeUnlockCountdown, false);
    }
  });

  it('Supporter Pack offerings preserve Monthly ($4.99), 3 Months ($13.50), 6 Months ($26.00) and strict 3-day trial rule', () => {
    assert.equal(SUPPORTER_OFFERINGS.length, 3);
    assert.equal(SUPPORTER_OFFERINGS[0].localizedPriceString, '$4.99');
    assert.equal(SUPPORTER_OFFERINGS[1].localizedPriceString, '$13.50');
    assert.equal(SUPPORTER_OFFERINGS[2].localizedPriceString, '$26.00');

    assert.equal(isEligibleForFreeTrialDisplay(SUPPORTER_OFFERINGS[0]), true);
    assert.equal(isEligibleForFreeTrialDisplay(SUPPORTER_OFFERINGS[1]), false);
    assert.equal(isEligibleForFreeTrialDisplay(SUPPORTER_OFFERINGS[2]), false);

    // When store product does not offer trial or user is ineligible, never advertise trial
    assert.equal(
      isEligibleForFreeTrialDisplay({
        ...SUPPORTER_OFFERINGS[0],
        isTrialEligible: false,
      }),
      false,
    );
  });

  it('All 9 Collage templates have valid slot geometry and 2..6 photo bounds', () => {
    assert.equal(COLLAGE_TEMPLATES.length, 9);
    for (const tpl of COLLAGE_TEMPLATES) {
      assert.ok(tpl.minPhotos >= 2, `${tpl.id} minPhotos >= 2`);
      assert.ok(tpl.maxPhotos <= 6, `${tpl.id} maxPhotos <= 6`);
      assert.equal(tpl.slots.length, tpl.maxPhotos);
    }
  });
});
