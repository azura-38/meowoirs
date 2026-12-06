import React, { useEffect, useMemo, useState } from 'react';
import {
  Award,
  BookOpen,
  Calendar,
  Check,
  ChevronRight,
  Clock,
  Download,
  FileText,
  Grid,
  Heart,
  Home,
  Image as ImageIcon,
  Layers,
  Lock,
  Plus,
  RefreshCw,
  ShieldCheck,
  Sparkles,
  Trash2,
  User,
  X,
} from 'lucide-react';
import {
  COLLAGE_FEATURE_METADATA,
  COLLAGE_TEMPLATES,
  SUPPORTER_OFFERINGS,
  evaluateFeatureAccess,
  isEligibleForFreeTrialDisplay,
  type EarlyAccessFeatureMetadata,
} from './domain/earlyAccessEngine.ts';

interface CatProfile {
  id: string;
  name: string;
  type: 'home' | 'street';
  photoUrl: string;
  note: string;
}

interface MemoryItem {
  id: string;
  catId: string;
  catName: string;
  note: string;
  photoUrl: string;
  catMood: string;
  userMood: string;
  dateLabel: string;
}

interface SavedCollageItem {
  id: string;
  templateId: string;
  photoUrls: string[];
  includeText: boolean;
  quotePreset: string;
  customCaption: string;
  catName: string;
  dateText: string;
  includeBranding: boolean;
  createdAtLabel: string;
}

const INITIAL_CATS: CatProfile[] = [
  {
    id: 'cat-1',
    name: 'Pamuk',
    type: 'home',
    photoUrl: '/assets/onboarding/onboarding_step3_home.png',
    note: 'Sunbeam napper and quiet morning companion.',
  },
  {
    id: 'cat-2',
    name: 'Zeytin',
    type: 'street',
    photoUrl: '/assets/onboarding/onboarding_step3_street.png',
    note: 'Old neighborhood friend by the corner bakery.',
  },
  {
    id: 'cat-3',
    name: 'Tarçın',
    type: 'home',
    photoUrl: '/assets/onboarding/onboarding_step1_hero.png',
    note: 'Curious explorer of bookshelves and warm blankets.',
  },
];

const INITIAL_MEMORIES: MemoryItem[] = [
  {
    id: 'mem-1',
    catId: 'cat-1',
    catName: 'Pamuk',
    note: 'Fell asleep on the open notebook while morning light filled the room.',
    photoUrl: '/assets/onboarding/onboarding_step2_hero.png',
    catMood: 'Sleepy',
    userMood: 'Peaceful',
    dateLabel: 'Dec 9, 2026',
  },
  {
    id: 'mem-2',
    catId: 'cat-2',
    catName: 'Zeytin',
    note: 'Trotted over with a soft chirp when we brought her favorite treats.',
    photoUrl: '/assets/onboarding/onboarding_step3_street.png',
    catMood: 'Affectionate',
    userMood: 'Touched',
    dateLabel: 'Dec 7, 2026',
  },
  {
    id: 'mem-3',
    catId: 'cat-3',
    catName: 'Tarçın',
    note: 'Watched the raindrops on the window glass for twenty quiet minutes.',
    photoUrl: '/assets/onboarding/onboarding_step1_hero.png',
    catMood: 'Curious',
    userMood: 'Calm',
    dateLabel: 'Dec 4, 2026',
  },
];

const GALLERY_POOL = [
  {
    id: 'photo-1',
    label: 'Morning Sunbeam (Pamuk)',
    url: '/assets/onboarding/onboarding_step1_hero.png',
  },
  {
    id: 'photo-2',
    label: 'Afternoon Nap (Pamuk)',
    url: '/assets/onboarding/onboarding_step2_hero.png',
  },
  {
    id: 'photo-3',
    label: 'Cozy Window (Tarçın)',
    url: '/assets/onboarding/onboarding_step3_home.png',
  },
  {
    id: 'photo-4',
    label: 'Corner Bakery (Zeytin)',
    url: '/assets/onboarding/onboarding_step3_street.png',
  },
  {
    id: 'photo-5',
    label: 'Happy Purr (Avatar)',
    url: '/assets/avatars/01_cat_happy.png',
  },
  {
    id: 'photo-6',
    label: 'Playful Paws (Avatar)',
    url: '/assets/avatars/02_cat_play.png',
  },
];

const ROADMAP_FEATURES: EarlyAccessFeatureMetadata[] = [
  COLLAGE_FEATURE_METADATA,
  {
    featureId: 'cat_timeline',
    title: 'Cat Timeline',
    description:
      'Bring a cat’s memories together in chronological order, with date-based navigation, first encounters, and milestones.',
    launchDateIso: null,
    earlyAccessDurationDays: 90,
    requiresSupporterDuringEarlyAccess: true,
  },
  {
    featureId: 'on_this_day',
    title: 'On This Day',
    description:
      'Rediscover memories saved on the same date in previous years, bringing old photos and meaningful moments back to the surface.',
    launchDateIso: null,
    earlyAccessDurationDays: 90,
    requiresSupporterDuringEarlyAccess: true,
  },
  {
    featureId: 'our_story',
    title: 'Our Story',
    description:
      'A personal story page featuring the date you met your cat, meaningful milestones, selected photos, and special memories.',
    launchDateIso: null,
    earlyAccessDurationDays: 90,
    requiresSupporterDuringEarlyAccess: true,
  },
  {
    featureId: 'memory_reminders',
    title: 'Memory Reminders',
    description:
      'Optional local reminders, reminder preferences, and controlled notifications to revisit meaningful memories.',
    launchDateIso: null,
    earlyAccessDurationDays: 90,
    requiresSupporterDuringEarlyAccess: true,
  },
  {
    featureId: 'archive_improvements',
    title: 'Archive Improvements',
    description:
      'Improved memory search, date and cat filters, favorites, and faster archive navigation.',
    launchDateIso: null,
    earlyAccessDurationDays: 90,
    requiresSupporterDuringEarlyAccess: true,
  },
  {
    featureId: 'shareable_memory_designs',
    title: 'Shareable Memory Designs',
    description:
      'More collage layouts, additional visual themes, and story-style export formats for sharing selected memories.',
    launchDateIso: null,
    earlyAccessDurationDays: 90,
    requiresSupporterDuringEarlyAccess: true,
  },
  {
    featureId: 'personal_archive_tools',
    title: 'Personal Archive Tools',
    description:
      'Explore local archive export and restore options, improve file integrity, storage management, and protection against data loss.',
    launchDateIso: null,
    earlyAccessDurationDays: 90,
    requiresSupporterDuringEarlyAccess: true,
  },
];

const SIMULATED_DATES = [
  { label: 'Launch Day 0 (Dec 9, 2026)', iso: '2026-12-09T00:00:00.000Z' },
  { label: 'Day 45 (Jan 23, 2027)', iso: '2027-01-23T00:00:00.000Z' },
  { label: 'Last 6 Hours (Mar 8, 2027 18:00 UTC)', iso: '2027-03-08T18:00:00.000Z' },
  { label: 'Day 90 Free Unlock (Mar 9, 2027)', iso: '2027-03-09T00:00:00.000Z' },
  { label: 'Pre-Launch (Dec 5, 2026)', iso: '2026-12-05T00:00:00.000Z' },
];

export default function App() {
  const [activeTab, setActiveTab] = useState<
    'home' | 'collage' | 'coming_soon' | 'profile'
  >('home');
  const [isSupporterActive, setIsSupporterActive] = useState<boolean>(false);
  const [simulatedDateIso, setSimulatedDateIso] = useState<string>(
    '2026-12-09T00:00:00.000Z',
  );
  const [showPaywallModal, setShowPaywallModal] = useState<boolean>(false);
  const [showLegalModal, setShowLegalModal] = useState<
    null | 'privacy' | 'terms' | 'release_report'
  >(null);

  // Paywall state
  const [selectedPackageId, setSelectedPackageId] =
    useState<string>('$rc_monthly');
  const [isTrialEligible, setIsTrialEligible] = useState<boolean>(true);
  const [paywallFeedback, setPaywallFeedback] = useState<string | null>(null);

  // Collage studio state
  const [cats] = useState<CatProfile[]>(INITIAL_CATS);
  const [memories] = useState<MemoryItem[]>(INITIAL_MEMORIES);
  const [galleryPhotos] = useState(GALLERY_POOL);
  const [selectedTemplateId, setSelectedTemplateId] =
    useState<string>('classic_grid');
  const [selectedPhotoUrls, setSelectedPhotoUrls] = useState<string[]>([
    GALLERY_POOL[0].url,
    GALLERY_POOL[1].url,
    GALLERY_POOL[2].url,
    GALLERY_POOL[3].url,
  ]);
  const [includeText, setIncludeText] = useState<boolean>(false);
  const [quotePreset, setQuotePreset] = useState<string>('none');
  const [customCaption, setCustomCaption] = useState<string>('');
  const [selectedCatName, setSelectedCatName] = useState<string>('');
  const [dateText, setDateText] = useState<string>('2026-12-09');
  const [includeBranding, setIncludeBranding] = useState<boolean>(false);
  const [savedCollages, setSavedCollages] = useState<SavedCollageItem[]>([]);
  const [collageStatusToast, setCollageStatusToast] = useState<string | null>(
    null,
  );

  useEffect(() => {
    try {
      const raw = localStorage.getItem('meowoirs_saved_collages_v1');
      if (raw) {
        setSavedCollages(JSON.parse(raw));
      }
    } catch {
      // ignore storage errors
    }
  }, []);

  const persistCollages = (next: SavedCollageItem[]) => {
    setSavedCollages(next);
    try {
      localStorage.setItem('meowoirs_saved_collages_v1', JSON.stringify(next));
    } catch {
      // ignore
    }
  };

  const collageAccess = useMemo(
    () =>
      evaluateFeatureAccess({
        feature: COLLAGE_FEATURE_METADATA,
        hasSupporterEntitlement: isSupporterActive,
        nowUtcIso: simulatedDateIso,
      }),
    [isSupporterActive, simulatedDateIso],
  );

  const selectedTemplate = useMemo(
    () =>
      COLLAGE_TEMPLATES.find((t) => t.id === selectedTemplateId) ??
      COLLAGE_TEMPLATES[0],
    [selectedTemplateId],
  );

  const handleSelectTemplate = (templateId: string) => {
    const tpl =
      COLLAGE_TEMPLATES.find((t) => t.id === templateId) ??
      COLLAGE_TEMPLATES[0];
    setSelectedTemplateId(tpl.id);
    if (selectedPhotoUrls.length < tpl.minPhotos) {
      const needed = tpl.minPhotos - selectedPhotoUrls.length;
      const extras = galleryPhotos
        .map((g) => g.url)
        .filter((u) => !selectedPhotoUrls.includes(u))
        .slice(0, needed);
      setSelectedPhotoUrls([...selectedPhotoUrls, ...extras]);
    } else if (selectedPhotoUrls.length > tpl.maxPhotos) {
      setSelectedPhotoUrls(selectedPhotoUrls.slice(0, tpl.maxPhotos));
    }
  };

  const toggleGalleryPhoto = (url: string) => {
    if (selectedPhotoUrls.includes(url)) {
      if (selectedPhotoUrls.length <= 2) {
        setCollageStatusToast(
          `At least ${selectedTemplate.minPhotos} photos are required for ${selectedTemplate.name}.`,
        );
        return;
      }
      setSelectedPhotoUrls(selectedPhotoUrls.filter((u) => u !== url));
    } else {
      if (selectedPhotoUrls.length >= 6) {
        setCollageStatusToast('Maximum 6 photos per collage.');
        return;
      }
      setSelectedPhotoUrls([...selectedPhotoUrls, url]);
    }
  };

  const handleSaveCollage = () => {
    if (
      selectedPhotoUrls.length < selectedTemplate.minPhotos ||
      selectedPhotoUrls.length > selectedTemplate.maxPhotos
    ) {
      setCollageStatusToast(
        `Please select between ${selectedTemplate.minPhotos} and ${selectedTemplate.maxPhotos} photos for ${selectedTemplate.name}.`,
      );
      return;
    }

    const newCollage: SavedCollageItem = {
      id: `col-${Date.now()}`,
      templateId: selectedTemplate.id,
      photoUrls: [...selectedPhotoUrls],
      includeText,
      quotePreset,
      customCaption,
      catName: selectedCatName,
      dateText,
      includeBranding,
      createdAtLabel: 'Dec 9, 2026',
    };
    persistCollages([newCollage, ...savedCollages]);
    setCollageStatusToast(
      'Collage saved to app-owned collages/ archive. Original gallery photos remain untouched.',
    );
  };

  const handleDeleteCollage = (id: string) => {
    persistCollages(savedCollages.filter((c) => c.id !== id));
    setCollageStatusToast(
      'Saved collage removed from collages/. All original gallery photos are preserved.',
    );
  };

  const resolveDisplayQuote = (preset: string, custom: string) => {
    if (custom.trim()) return custom.trim();
    switch (preset) {
      case 'favorite_moments':
        return 'Our favorite moments';
      case 'little_paws':
        return 'Little paws, big memories';
      case 'story_worth_keeping':
        return 'A story worth keeping';
      default:
        return '';
    }
  };

  // Expose deterministic state hook for automated inspection
  useEffect(() => {
    (window as unknown as Record<string, unknown>).__MEOWOIRS_STATE__ = {
      version: '0.2.0+7',
      legalVersion: '1.3',
      effectiveDate: '2026-12-09',
      entitlementId: 'premium',
      customerFacingMembership: 'Supporter Pack',
      isSupporterActive,
      simulatedDateIso,
      collageAccess,
      savedCollagesCount: savedCollages.length,
      galleryPhotosCount: galleryPhotos.length,
    };
  }, [
    isSupporterActive,
    simulatedDateIso,
    collageAccess,
    savedCollages.length,
    galleryPhotos.length,
  ]);

  return (
    <div className="min-h-screen bg-[#FFF9F2] text-[#2B211C] flex flex-col">
      {/* Top Release & 90-Day Early-Access Verification Bar */}
      <div
        data-testid="qa-simulation-bar"
        className="bg-[#211A16] text-[#F6EFE8] border-b border-[#3E3129] px-4 py-2.5 text-xs"
      >
        <div className="max-w-6xl mx-auto flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-center gap-2.5">
            <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md bg-[#E0A94E]/20 text-[#E0A94E] font-bold tracking-wider">
              <Sparkles className="w-3.5 h-3.5" />
              MEOWOIRS v0.2.0+7 • LEGAL v1.3 (2026-12-09)
            </span>
            <span className="text-[#C8B9AB] hidden sm:inline">
              RevenueCat Entitlement:{' '}
              <code className="text-[#F6EFE8] font-mono">premium</code> →{' '}
              <strong className="text-[#E0A94E]">Supporter Pack</strong>
            </span>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            {/* Supporter Entitlement Switch */}
            <button
              type="button"
              data-testid="toggle-supporter-btn"
              onClick={() => setIsSupporterActive((prev) => !prev)}
              className={`px-3 py-1 rounded-md font-semibold transition flex items-center gap-1.5 cursor-pointer ${
                isSupporterActive
                  ? 'bg-[#81B29A] text-[#171210]'
                  : 'bg-[#362B24] text-[#F6EFE8] hover:bg-[#483930]'
              }`}
            >
              <Award className="w-3.5 h-3.5" />
              {isSupporterActive
                ? 'Entitlement: Active Supporter (Ad-Free)'
                : 'Entitlement: Free User (Ads Enabled)'}
            </button>

            {/* Simulated UTC Date Selector for 90-Day Engine */}
            <label className="flex items-center gap-1.5 bg-[#2D241E] border border-[#46372E] rounded-md px-2.5 py-1">
              <Clock className="w-3.5 h-3.5 text-[#E0A94E]" />
              <span className="text-[#C8B9AB]">UTC Clock:</span>
              <select
                data-testid="simulated-date-select"
                value={simulatedDateIso}
                onChange={(e) => setSimulatedDateIso(e.target.value)}
                className="bg-transparent text-[#F6EFE8] font-semibold focus:outline-none cursor-pointer"
              >
                {SIMULATED_DATES.map((d) => (
                  <option
                    key={d.iso}
                    value={d.iso}
                    className="bg-[#211A16] text-[#F6EFE8]"
                  >
                    {d.label}
                  </option>
                ))}
              </select>
            </label>

            <button
              type="button"
              data-testid="open-release-audit-btn"
              onClick={() => setShowLegalModal('release_report')}
              className="px-2.5 py-1 rounded-md bg-[#E0A94E]/15 border border-[#E0A94E]/40 text-[#E0A94E] font-semibold hover:bg-[#E0A94E]/25 cursor-pointer"
            >
              Release Report
            </button>
          </div>
        </div>
      </div>

      {/* Main Header Navigation */}
      <header className="sticky top-0 z-20 bg-[#FFF9F2]/95 backdrop-blur border-b border-[#EFE3D5]">
        <div className="max-w-6xl mx-auto px-4 py-3.5 flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <img
              src="/assets/app_icon.png"
              alt="Meowoirs Logo"
              className="w-10 h-10 rounded-xl border border-[#E8D7C5] object-cover"
            />
            <div>
              <div className="flex items-center gap-2">
                <span className="font-serif-editorial text-2xl font-bold tracking-tight text-[#2B211C]">
                  Meowoirs
                </span>
                {isSupporterActive && (
                  <span
                    data-testid="header-supporter-badge"
                    className="px-2 py-0.5 text-[10px] font-extrabold tracking-wider uppercase rounded bg-[#211A16] text-[#E0A94E] border border-[#E0A94E]/40"
                  >
                    SUPPORTER PACK
                  </span>
                )}
              </div>
              <p className="text-xs text-[#7C6A5E]">
                Every cat has a story. • Offline-first cat memory sanctuary
              </p>
            </div>
          </div>

          <nav className="flex items-center gap-1.5">
            <button
              type="button"
              data-testid="nav-home"
              onClick={() => setActiveTab('home')}
              className={`px-3.5 py-2 rounded-xl text-sm font-semibold flex items-center gap-1.5 transition cursor-pointer ${
                activeTab === 'home'
                  ? 'bg-[#F4A261] text-white shadow-xs'
                  : 'text-[#5A493E] hover:bg-[#F5EBE0]'
              }`}
            >
              <Home className="w-4 h-4" />
              Home
            </button>
            <button
              type="button"
              data-testid="nav-collage"
              onClick={() => setActiveTab('collage')}
              className={`px-3.5 py-2 rounded-xl text-sm font-semibold flex items-center gap-1.5 transition cursor-pointer ${
                activeTab === 'collage'
                  ? 'bg-[#F4A261] text-white shadow-xs'
                  : 'text-[#5A493E] hover:bg-[#F5EBE0]'
              }`}
            >
              <Grid className="w-4 h-4" />
              Memory Collage
              <span
                className={`text-[10px] px-1.5 py-0.5 rounded font-extrabold ${
                  collageAccess.isAccessible
                    ? 'bg-[#81B29A]/25 text-[#2D6A4F]'
                    : 'bg-[#F4A261]/20 text-[#B45309]'
                }`}
              >
                {collageAccess.visibilityStatus === 'availableNow'
                  ? 'OPEN'
                  : collageAccess.visibilityStatus === 'supporterEarlyAccess'
                    ? `${collageAccess.remainingDays}d`
                    : 'SOON'}
              </span>
            </button>
            <button
              type="button"
              data-testid="nav-coming-soon"
              onClick={() => setActiveTab('coming_soon')}
              className={`px-3.5 py-2 rounded-xl text-sm font-semibold flex items-center gap-1.5 transition cursor-pointer ${
                activeTab === 'coming_soon'
                  ? 'bg-[#F4A261] text-white shadow-xs'
                  : 'text-[#5A493E] hover:bg-[#F5EBE0]'
              }`}
            >
              <Sparkles className="w-4 h-4" />
              Coming Soon
            </button>
            <button
              type="button"
              data-testid="nav-profile"
              onClick={() => setActiveTab('profile')}
              className={`px-3.5 py-2 rounded-xl text-sm font-semibold flex items-center gap-1.5 transition cursor-pointer ${
                activeTab === 'profile'
                  ? 'bg-[#F4A261] text-white shadow-xs'
                  : 'text-[#5A493E] hover:bg-[#F5EBE0]'
              }`}
            >
              <User className="w-4 h-4" />
              Profile & Legal
            </button>
            <button
              type="button"
              data-testid="open-paywall-btn"
              onClick={() => setShowPaywallModal(true)}
              className="ml-1 px-3.5 py-2 rounded-xl text-sm font-bold bg-[#211A16] text-[#E0A94E] border border-[#E0A94E]/45 hover:bg-[#2E241E] transition flex items-center gap-1.5 cursor-pointer"
            >
              <Award className="w-4 h-4" />
              Supporter Pack
            </button>
          </nav>
        </div>
      </header>

      {/* Main Content Area */}
      <main className="flex-1 max-w-6xl w-full mx-auto px-4 py-6">
        {/* HOME TAB */}
        {activeTab === 'home' && (
          <div className="space-y-8">
            {/* Centralized Collage & Supporter Pack Hero Banner */}
            <section
              data-testid="home-early-access-card"
              className="rounded-2xl bg-gradient-to-r from-[#211A16] via-[#2B221C] to-[#211A16] text-[#F6EFE8] p-6 border border-[#E0A94E]/35 shadow-sm flex flex-col md:flex-row items-start md:items-center justify-between gap-6"
            >
              <div className="space-y-2 max-w-2xl">
                <div className="flex flex-wrap items-center gap-2">
                  <span
                    data-testid="home-collage-badge"
                    className="px-2.5 py-0.5 rounded text-[11px] font-extrabold tracking-wider uppercase bg-[#E0A94E]/20 text-[#E0A94E] border border-[#E0A94E]/40"
                  >
                    {collageAccess.visibilityStatus === 'comingSoon'
                      ? 'COMING SOON'
                      : collageAccess.visibilityStatus ===
                          'supporterEarlyAccess'
                        ? 'SUPPORTER EARLY ACCESS'
                        : 'AVAILABLE NOW'}
                  </span>
                  <span className="text-xs text-[#C8B9AB]">
                    Launch: Dec 9, 2026 • Public Free Unlock: Mar 9, 2027 (90
                    Days)
                  </span>
                </div>
                <h1 className="font-serif-editorial text-2xl md:text-3xl font-bold text-[#F6EFE8]">
                  Support the stories. Unlock more memories.
                </h1>
                <p className="text-sm text-[#C8B9AB] leading-relaxed">
                  {collageAccess.showFreeUnlockCountdown
                    ? collageAccess.isUnder24HoursRemaining
                      ? `Memory Collage is live now for Supporter Pack members. Free for everyone in ${collageAccess.remainingHours} hours (March 9, 2027).`
                      : `Memory Collage is live now for Supporter Pack members. Free for everyone in ${collageAccess.remainingDays} days (March 9, 2027).`
                    : collageAccess.isAccessible
                      ? isSupporterActive
                        ? 'Memory Collage is unlocked with your active Supporter Pack membership — enjoy all 9 editorial layouts ad-free.'
                        : 'The 90-day early-access period has completed! Memory Collage is now permanently free for everyone.'
                      : 'Memory Collage launches on December 9, 2026 with 90-day early access for Supporter Pack members.'}
                </p>
              </div>

              <div className="flex flex-wrap items-center gap-3 shrink-0">
                {collageAccess.isAccessible ? (
                  <button
                    type="button"
                    data-testid="home-create-collage-cta"
                    onClick={() => setActiveTab('collage')}
                    className="px-5 py-3 rounded-xl font-bold text-sm bg-[#81B29A] text-[#171210] hover:bg-[#71A38A] transition flex items-center gap-2 cursor-pointer"
                  >
                    <Grid className="w-4 h-4" />
                    Create Collage
                  </button>
                ) : (
                  <button
                    type="button"
                    data-testid="home-unlock-supporter-cta"
                    onClick={() => setShowPaywallModal(true)}
                    className="px-5 py-3 rounded-xl font-bold text-sm bg-[#E0A94E] text-[#191411] hover:bg-[#E7B560] transition flex items-center gap-2 cursor-pointer"
                  >
                    <Award className="w-4 h-4" />
                    Unlock with Supporter Pack
                  </button>
                )}
                <button
                  type="button"
                  onClick={() => setActiveTab('coming_soon')}
                  className="px-4 py-3 rounded-xl font-semibold text-sm bg-[#31261F] text-[#F6EFE8] border border-[#4A3B31] hover:bg-[#3D3027] transition cursor-pointer"
                >
                  View 90-Day Roadmap
                </button>
              </div>
            </section>

            {/* Your Cats Horizontal Section */}
            <section className="space-y-3">
              <div className="flex items-center justify-between">
                <div>
                  <h2 className="font-serif-editorial text-xl font-bold text-[#2B211C]">
                    Your Cats
                  </h2>
                  <p className="text-xs text-[#7C6A5E]">
                    {cats.length} cat stories stored locally on device
                  </p>
                </div>
              </div>
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
                {cats.map((cat) => (
                  <div
                    key={cat.id}
                    className="bg-white rounded-2xl p-4 border border-[#EFE3D5] shadow-2xs flex items-center gap-4"
                  >
                    <img
                      src={cat.photoUrl}
                      alt={cat.name}
                      className="w-16 h-16 rounded-2xl object-cover border border-[#EFE3D5]"
                    />
                    <div className="min-w-0">
                      <div className="flex items-center gap-2">
                        <h3 className="font-bold text-[#2B211C] truncate">
                          {cat.name}
                        </h3>
                        <span
                          className={`text-[10px] font-bold px-2 py-0.5 rounded ${
                            cat.type === 'home'
                              ? 'bg-[#F4A261]/15 text-[#C86D28]'
                              : 'bg-[#81B29A]/20 text-[#2D6A4F]'
                          }`}
                        >
                          {cat.type === 'home' ? 'Home Cat' : 'Street Cat'}
                        </span>
                      </div>
                      <p className="text-xs text-[#7C6A5E] mt-1 line-clamp-2">
                        {cat.note}
                      </p>
                    </div>
                  </div>
                ))}
              </div>
            </section>

            {/* Recent Memories */}
            <section className="space-y-3">
              <div className="flex items-center justify-between">
                <h2 className="font-serif-editorial text-xl font-bold text-[#2B211C]">
                  Recent Memories
                </h2>
                <span className="text-xs text-[#7C6A5E]">
                  Preserved permanently in local SQLite/Drift storage
                </span>
              </div>
              <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
                {memories.map((mem) => (
                  <article
                    key={mem.id}
                    className="bg-white rounded-2xl overflow-hidden border border-[#EFE3D5] shadow-2xs flex flex-col"
                  >
                    <img
                      src={mem.photoUrl}
                      alt={mem.catName}
                      className="w-full h-44 object-cover"
                    />
                    <div className="p-4 flex-1 flex flex-col justify-between space-y-3">
                      <div>
                        <div className="flex items-center justify-between text-xs text-[#7C6A5E] mb-1.5">
                          <span className="font-bold text-[#2B211C]">
                            {mem.catName}
                          </span>
                          <span>{mem.dateLabel}</span>
                        </div>
                        <p className="text-sm text-[#4A3B31] italic leading-relaxed">
                          “{mem.note}”
                        </p>
                      </div>
                      <div className="flex items-center gap-2 pt-2 border-t border-[#F7EFE6]">
                        <span className="text-[11px] px-2.5 py-0.5 rounded-md bg-[#F4A261]/15 text-[#C86D28] font-semibold">
                          🐾 {mem.catMood}
                        </span>
                        <span className="text-[11px] px-2.5 py-0.5 rounded-md bg-[#9D8EC4]/15 text-[#5E4B8B] font-semibold">
                          ♡ {mem.userMood}
                        </span>
                      </div>
                    </div>
                  </article>
                ))}
              </div>
            </section>
          </div>
        )}

        {/* COLLAGE STUDIO TAB */}
        {activeTab === 'collage' && (
          <div className="space-y-6">
            {!collageAccess.isAccessible ? (
              /* Early-Access Lock View for Free Users during Days 0..89 */
              <div
                data-testid="collage-early-access-lock-card"
                className="max-w-2xl mx-auto bg-white rounded-2xl border border-[#F4A261]/40 p-8 text-center space-y-5 shadow-xs"
              >
                <div className="w-16 h-16 rounded-full bg-[#F4A261]/15 text-[#F4A261] mx-auto flex items-center justify-center">
                  <Lock className="w-8 h-8" />
                </div>
                <span
                  data-testid="collage-lock-badge"
                  className="inline-block px-3 py-1 rounded-md text-xs font-extrabold tracking-wider uppercase bg-[#F4A261]/15 text-[#C86D28]"
                >
                  {collageAccess.visibilityStatus === 'comingSoon'
                    ? 'COMING SOON'
                    : 'SUPPORTER EARLY ACCESS'}
                </span>
                <h1 className="font-serif-editorial text-3xl font-bold text-[#2B211C]">
                  Memory Collage Studio
                </h1>
                <p className="text-sm text-[#6B5A4E] max-w-lg mx-auto leading-relaxed">
                  Turn your favorite cat photos into warm, keepsake memory
                  collages across 9 editorial templates with optional text, cat
                  tags, and local high-resolution export.
                </p>

                {collageAccess.showFreeUnlockCountdown && (
                  <div
                    data-testid="collage-lock-countdown-box"
                    className="bg-[#FFF9F2] border border-[#F4A261]/35 rounded-xl p-4 max-w-md mx-auto space-y-1"
                  >
                    <p
                      data-testid="collage-lock-countdown-text"
                      className="text-base font-extrabold text-[#C86D28]"
                    >
                      {collageAccess.isUnder24HoursRemaining
                        ? `Free for everyone in ${collageAccess.remainingHours} hours`
                        : `Free for everyone in ${collageAccess.remainingDays} days`}
                    </p>
                    <p className="text-xs text-[#7C6A5E]">
                      Free unlock date: March 9, 2027 (2027-03-09)
                    </p>
                  </div>
                )}

                <div className="pt-2 flex flex-col sm:flex-row items-center justify-center gap-3">
                  <button
                    type="button"
                    data-testid="collage-lock-unlock-btn"
                    onClick={() => setShowPaywallModal(true)}
                    className="w-full sm:w-auto px-6 py-3.5 rounded-xl font-bold text-sm bg-[#F4A261] text-white hover:bg-[#E78F49] transition flex items-center justify-center gap-2 cursor-pointer"
                  >
                    <Award className="w-4 h-4" />
                    Unlock Now with Supporter Pack
                  </button>
                </div>
                <p className="text-xs text-[#8C7A6B]">
                  After the 90-day early-access window, Memory Collage unlocks
                  permanently for all users at no cost.
                </p>
              </div>
            ) : (
              /* Unlocked Full Collage Studio */
              <div
                data-testid="collage-editor-workspace"
                className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start"
              >
                {/* Left Column: Live Canvas Preview & Saved Archive */}
                <div className="lg:col-span-5 space-y-6">
                  <div className="bg-white rounded-2xl border border-[#EFE3D5] p-5 space-y-4 shadow-2xs">
                    <div className="flex items-center justify-between">
                      <div>
                        <span className="text-[11px] font-extrabold uppercase tracking-wider text-[#81B29A]">
                          AVAILABLE NOW • 9 TEMPLATES
                        </span>
                        <h2 className="font-serif-editorial text-xl font-bold text-[#2B211C]">
                          {selectedTemplate.name}
                        </h2>
                      </div>
                      <span className="text-xs font-semibold text-[#7C6A5E]">
                        {selectedPhotoUrls.length} / {selectedTemplate.maxPhotos}{' '}
                        photos
                      </span>
                    </div>

                    {/* Collage Canvas Frame */}
                    <div
                      data-testid="collage-canvas-preview"
                      className="w-full rounded-2xl bg-[#FFFDF9] border border-[#E6D9C8] p-4 shadow-inner flex flex-col justify-between"
                      style={{
                        aspectRatio: String(selectedTemplate.aspectRatio),
                      }}
                    >
                      <div className="relative flex-1 w-full overflow-hidden rounded-xl bg-[#F7EFE6]">
                        {selectedTemplate.slots.map((slot, idx) => {
                          const photoUrl = selectedPhotoUrls[idx];
                          return (
                            <div
                              key={idx}
                              style={{
                                position: 'absolute',
                                left: `${slot.left * 100}%`,
                                top: `${slot.top * 100}%`,
                                width: `${slot.width * 100}%`,
                                height: `${slot.height * 100}%`,
                                transform: slot.rotationDeg
                                  ? `rotate(${slot.rotationDeg}deg)`
                                  : undefined,
                              }}
                              className={`overflow-hidden transition-all ${
                                selectedTemplate.isPolaroidStyle
                                  ? 'bg-white p-1.5 pb-5 shadow-md rounded-md border border-[#E5D9CA]'
                                  : selectedTemplate.isMemoryBoardStyle
                                    ? 'bg-white p-1 shadow-sm rounded-lg border border-[#E5D9CA]'
                                    : 'rounded-lg'
                              }`}
                            >
                              {photoUrl ? (
                                <img
                                  src={photoUrl}
                                  alt={`Collage slot ${idx + 1}`}
                                  className="w-full h-full object-cover rounded-xs"
                                />
                              ) : (
                                <div className="w-full h-full bg-[#EFE4D6] flex items-center justify-center text-[#9E8C7D] text-xs font-semibold">
                                  Slot {idx + 1}
                                </div>
                              )}
                            </div>
                          );
                        })}
                      </div>

                      {/* Optional Text Overlay (Off by default) */}
                      {includeText && (
                        <div
                          data-testid="collage-overlay-text"
                          className="pt-3 text-center space-y-0.5"
                        >
                          {resolveDisplayQuote(quotePreset, customCaption) && (
                            <p className="font-serif-editorial text-sm font-bold text-[#2B211C]">
                              {resolveDisplayQuote(quotePreset, customCaption)}
                            </p>
                          )}
                          {(selectedCatName || dateText) && (
                            <p className="text-[11px] text-[#7C6A5E]">
                              {[selectedCatName, dateText]
                                .filter(Boolean)
                                .join(' • ')}
                            </p>
                          )}
                        </div>
                      )}

                      {/* Optional Subtle Branding (Off by default) */}
                      {includeBranding && (
                        <div
                          data-testid="collage-overlay-branding"
                          className="pt-1.5 text-right"
                        >
                          <span className="text-[10px] tracking-widest uppercase font-semibold text-[#9E8B7C]">
                            Meowoirs
                          </span>
                        </div>
                      )}
                    </div>

                    {/* Save & Export Actions */}
                    <div className="flex gap-3">
                      <button
                        type="button"
                        data-testid="collage-save-btn"
                        onClick={handleSaveCollage}
                        className="flex-1 py-3 px-4 rounded-xl font-bold text-sm bg-[#F4A261] text-white hover:bg-[#E68E49] transition flex items-center justify-center gap-2 cursor-pointer"
                      >
                        <Download className="w-4 h-4" />
                        Save Collage Locally
                      </button>
                    </div>

                    {collageStatusToast && (
                      <div
                        data-testid="collage-status-toast"
                        className="p-3 rounded-xl bg-[#FFF9F2] border border-[#E6D5C3] text-xs text-[#4A3B31] font-medium"
                      >
                        {collageStatusToast}
                      </div>
                    )}
                  </div>

                  {/* Saved Collages Local Archive */}
                  <div className="bg-white rounded-2xl border border-[#EFE3D5] p-5 space-y-3">
                    <div className="flex items-center justify-between">
                      <h3 className="font-serif-editorial text-lg font-bold text-[#2B211C]">
                        Saved Collages ({savedCollages.length})
                      </h3>
                      <span className="text-[11px] text-[#7C6A5E]">
                        App-owned <code>collages/</code> sandbox
                      </span>
                    </div>
                    {savedCollages.length === 0 ? (
                      <p className="text-xs text-[#7C6A5E]">
                        No collages saved yet. Choose a template and tap “Save
                        Collage Locally”.
                      </p>
                    ) : (
                      <div className="space-y-2.5">
                        {savedCollages.map((item) => (
                          <div
                            key={item.id}
                            data-testid="saved-collage-item"
                            className="p-3 rounded-xl bg-[#FFF9F2] border border-[#EFE3D5] flex items-center justify-between gap-3"
                          >
                            <div className="flex items-center gap-3 min-w-0">
                              <img
                                src={item.photoUrls[0]}
                                alt="Saved collage thumbnail"
                                className="w-11 h-11 rounded-lg object-cover border border-[#E5D7C6]"
                              />
                              <div className="min-w-0">
                                <p className="text-xs font-bold text-[#2B211C] truncate">
                                  {COLLAGE_TEMPLATES.find(
                                    (t) => t.id === item.templateId,
                                  )?.name ?? item.templateId}{' '}
                                  ({item.photoUrls.length} photos)
                                </p>
                                <p className="text-[11px] text-[#7C6A5E]">
                                  Saved {item.createdAtLabel} • Original photos
                                  protected
                                </p>
                              </div>
                            </div>
                            <button
                              type="button"
                              data-testid="delete-saved-collage-btn"
                              onClick={() => handleDeleteCollage(item.id)}
                              className="p-2 rounded-lg text-[#B91C1C] hover:bg-[#FEE2E2] transition cursor-pointer"
                              title="Delete saved collage without deleting original photos"
                            >
                              <Trash2 className="w-4 h-4" />
                            </button>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>
                </div>

                {/* Right Column: 9 Templates, Photo Picker (2..6), Opt-In Text & Opt-In Branding */}
                <div className="lg:col-span-7 space-y-6">
                  {/* 1. Template Picker (All 9 Required Templates) */}
                  <div className="bg-white rounded-2xl border border-[#EFE3D5] p-5 space-y-3">
                    <h3 className="font-serif-editorial text-lg font-bold text-[#2B211C]">
                      1. Choose Layout Template (9 Editorial Layouts)
                    </h3>
                    <div className="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
                      {COLLAGE_TEMPLATES.map((tpl) => {
                        const isSelected = tpl.id === selectedTemplate.id;
                        return (
                          <button
                            key={tpl.id}
                            type="button"
                            data-testid={`template-btn-${tpl.id}`}
                            onClick={() => handleSelectTemplate(tpl.id)}
                            className={`p-3 rounded-xl text-left border transition cursor-pointer ${
                              isSelected
                                ? 'bg-[#FFF5EB] border-[#F4A261] ring-1 ring-[#F4A261]'
                                : 'bg-[#FFFDF9] border-[#EFE3D5] hover:bg-[#FAF2E8]'
                            }`}
                          >
                            <div className="flex items-center justify-between">
                              <span className="text-xs font-bold text-[#2B211C]">
                                {tpl.name}
                              </span>
                              <span className="text-[10px] font-semibold px-1.5 py-0.5 rounded bg-[#EFE3D5] text-[#5A493E]">
                                {tpl.minPhotos === tpl.maxPhotos
                                  ? `${tpl.minPhotos}P`
                                  : `${tpl.minPhotos}–${tpl.maxPhotos}P`}
                              </span>
                            </div>
                            <p className="text-[11px] text-[#7C6A5E] mt-1 line-clamp-1">
                              {tpl.subtitle}
                            </p>
                          </button>
                        );
                      })}
                    </div>
                  </div>

                  {/* 2. Photo Selection (2 to 6 photos) */}
                  <div className="bg-white rounded-2xl border border-[#EFE3D5] p-5 space-y-3">
                    <div className="flex items-center justify-between">
                      <h3 className="font-serif-editorial text-lg font-bold text-[#2B211C]">
                        2. Select Photos (2–6 Local Photos)
                      </h3>
                      <span className="text-xs text-[#7C6A5E]">
                        Tap to toggle • Reorder or replace anytime
                      </span>
                    </div>
                    <div className="grid grid-cols-2 sm:grid-cols-3 gap-3">
                      {galleryPhotos.map((photo) => {
                        const selectedIdx = selectedPhotoUrls.indexOf(
                          photo.url,
                        );
                        const isSelected = selectedIdx !== -1;
                        return (
                          <button
                            key={photo.id}
                            type="button"
                            onClick={() => toggleGalleryPhoto(photo.url)}
                            className={`group relative rounded-xl overflow-hidden border-2 text-left transition cursor-pointer ${
                              isSelected
                                ? 'border-[#F4A261]'
                                : 'border-transparent opacity-80 hover:opacity-100'
                            }`}
                          >
                            <img
                              src={photo.url}
                              alt={photo.label}
                              className="w-full h-24 object-cover"
                            />
                            <div className="p-2 bg-[#FFFDF9] flex items-center justify-between">
                              <span className="text-[11px] font-semibold text-[#2B211C] truncate">
                                {photo.label}
                              </span>
                              {isSelected && (
                                <span className="w-5 h-5 rounded-full bg-[#F4A261] text-white text-[10px] font-bold flex items-center justify-center shrink-0">
                                  {selectedIdx + 1}
                                </span>
                              )}
                            </div>
                          </button>
                        );
                      })}
                    </div>
                  </div>

                  {/* 3. Opt-In Text & Opt-In Branding Controls (OFF by default) */}
                  <div className="bg-white rounded-2xl border border-[#EFE3D5] p-5 space-y-4">
                    <h3 className="font-serif-editorial text-lg font-bold text-[#2B211C]">
                      3. Optional Text & Subtle Branding (Off by Default)
                    </h3>

                    <label className="flex items-center justify-between p-3 rounded-xl bg-[#FFF9F2] border border-[#EFE3D5] cursor-pointer">
                      <div>
                        <p className="text-sm font-semibold text-[#2B211C]">
                          Include Optional Text & Date
                        </p>
                        <p className="text-xs text-[#7C6A5E]">
                          Add a gentle preset quote, custom caption, cat name,
                          or date
                        </p>
                      </div>
                      <input
                        type="checkbox"
                        data-testid="collage-toggle-text"
                        checked={includeText}
                        onChange={(e) => setIncludeText(e.target.checked)}
                        className="w-4 h-4 accent-[#F4A261]"
                      />
                    </label>

                    {includeText && (
                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 p-3.5 rounded-xl bg-[#FFFDF9] border border-[#EFE3D5]">
                        <div className="sm:col-span-2 space-y-1.5">
                          <label className="text-xs font-semibold text-[#5A493E]">
                            Warm Quote Preset
                          </label>
                          <div className="flex flex-wrap gap-2">
                            {[
                              { id: 'none', label: 'No preset' },
                              {
                                id: 'favorite_moments',
                                label: '“Our favorite moments”',
                              },
                              {
                                id: 'little_paws',
                                label: '“Little paws, big memories”',
                              },
                              {
                                id: 'story_worth_keeping',
                                label: '“A story worth keeping”',
                              },
                            ].map((q) => (
                              <button
                                key={q.id}
                                type="button"
                                onClick={() => setQuotePreset(q.id)}
                                className={`px-2.5 py-1.5 rounded-lg text-xs font-semibold border cursor-pointer ${
                                  quotePreset === q.id
                                    ? 'bg-[#F4A261] text-white border-[#F4A261]'
                                    : 'bg-white text-[#4A3B31] border-[#E5D7C6]'
                                }`}
                              >
                                {q.label}
                              </button>
                            ))}
                          </div>
                        </div>
                        <div>
                          <label className="text-xs font-semibold text-[#5A493E] block mb-1">
                            Custom Caption (Optional)
                          </label>
                          <input
                            type="text"
                            value={customCaption}
                            onChange={(e) => setCustomCaption(e.target.value)}
                            placeholder="e.g., Sunday sunbeams"
                            className="w-full px-3 py-2 rounded-lg border border-[#E5D7C6] text-xs bg-white"
                          />
                        </div>
                        <div>
                          <label className="text-xs font-semibold text-[#5A493E] block mb-1">
                            Cat Name & Date (Optional)
                          </label>
                          <div className="flex gap-2">
                            <select
                              value={selectedCatName}
                              onChange={(e) =>
                                setSelectedCatName(e.target.value)
                              }
                              className="px-2.5 py-2 rounded-lg border border-[#E5D7C6] text-xs bg-white"
                            >
                              <option value="">No cat tag</option>
                              {cats.map((c) => (
                                <option key={c.id} value={c.name}>
                                  {c.name}
                                </option>
                              ))}
                            </select>
                            <input
                              type="text"
                              value={dateText}
                              onChange={(e) => setDateText(e.target.value)}
                              className="w-full px-2.5 py-2 rounded-lg border border-[#E5D7C6] text-xs bg-white"
                            />
                          </div>
                        </div>
                      </div>
                    )}

                    <label className="flex items-center justify-between p-3 rounded-xl bg-[#FFF9F2] border border-[#EFE3D5] cursor-pointer">
                      <div>
                        <p className="text-sm font-semibold text-[#2B211C]">
                          Include subtle Meowoirs signature
                        </p>
                        <p className="text-xs text-[#7C6A5E]">
                          Off by default — never adds a forced watermark
                        </p>
                      </div>
                      <input
                        type="checkbox"
                        data-testid="collage-toggle-branding"
                        checked={includeBranding}
                        onChange={(e) => setIncludeBranding(e.target.checked)}
                        className="w-4 h-4 accent-[#F4A261]"
                      />
                    </label>
                  </div>
                </div>
              </div>
            )}
          </div>
        )}

        {/* COMING SOON & 90-DAY EARLY ACCESS ROADMAP TAB */}
        {activeTab === 'coming_soon' && (
          <div className="space-y-6">
            <div className="bg-white rounded-2xl border border-[#EFE3D5] p-6 text-center max-w-3xl mx-auto space-y-2">
              <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-md text-xs font-extrabold uppercase tracking-wider bg-[#9D8EC4]/15 text-[#5E4B8B]">
                <Sparkles className="w-3.5 h-3.5" />
                90-Day Early-Access Feature System
              </span>
              <h1 className="font-serif-editorial text-2xl md:text-3xl font-bold text-[#2B211C]">
                Coming Soon & Supporter Early Access
              </h1>
              <p className="text-sm text-[#6B5A4E] max-w-xl mx-auto">
                Every new feature launches immediately for Supporter Pack
                members and unlocks permanently for all users 90 calendar days
                after its launch date.
              </p>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {ROADMAP_FEATURES.map((feat, idx) => {
                const evaluation = evaluateFeatureAccess({
                  feature: feat,
                  hasSupporterEntitlement: isSupporterActive,
                  nowUtcIso: simulatedDateIso,
                });
                const isCollage = feat.featureId === 'memory_collage';

                return (
                  <div
                    key={feat.featureId}
                    data-testid={`roadmap-card-${feat.featureId}`}
                    className="bg-white rounded-2xl border border-[#EFE3D5] p-5 flex flex-col justify-between space-y-4 shadow-2xs"
                  >
                    <div className="space-y-2">
                      <div className="flex items-center justify-between gap-2">
                        <span
                          data-testid={`roadmap-badge-${feat.featureId}`}
                          className={`px-2.5 py-0.5 rounded text-[10px] font-extrabold tracking-wider uppercase ${
                            evaluation.visibilityStatus === 'availableNow'
                              ? 'bg-[#81B29A]/20 text-[#2D6A4F]'
                              : evaluation.visibilityStatus ===
                                  'supporterEarlyAccess'
                                ? 'bg-[#F4A261]/20 text-[#C86D28]'
                                : 'bg-[#9D8EC4]/20 text-[#5E4B8B]'
                          }`}
                        >
                          {evaluation.visibilityStatus === 'availableNow'
                            ? 'AVAILABLE NOW'
                            : evaluation.visibilityStatus ===
                                'supporterEarlyAccess'
                              ? 'SUPPORTER EARLY ACCESS'
                              : 'COMING SOON'}
                        </span>
                        <span className="text-xs font-semibold text-[#8C7A6B]">
                          #{idx + 1}
                        </span>
                      </div>

                      <h3 className="font-serif-editorial text-lg font-bold text-[#2B211C]">
                        {feat.title}
                      </h3>
                      <p className="text-xs text-[#6B5A4E] leading-relaxed">
                        {feat.description}
                      </p>
                    </div>

                    {isCollage ? (
                      <div className="pt-2 border-t border-[#F6ECE0] space-y-3">
                        {evaluation.showFreeUnlockCountdown && (
                          <div
                            data-testid="roadmap-collage-countdown"
                            className="p-3 rounded-xl bg-[#FFF9F2] border border-[#F4A261]/35 flex items-center justify-between"
                          >
                            <div>
                              <p className="text-xs font-extrabold text-[#C86D28]">
                                {evaluation.isUnder24HoursRemaining
                                  ? `Free for everyone in ${evaluation.remainingHours} hours`
                                  : `Free for everyone in ${evaluation.remainingDays} days`}
                              </p>
                              <p className="text-[11px] text-[#7C6A5E]">
                                Free unlock date: March 9, 2027 (2027-03-09)
                              </p>
                            </div>
                            <Clock className="w-4 h-4 text-[#F4A261]" />
                          </div>
                        )}

                        {evaluation.isAccessible ? (
                          <button
                            type="button"
                            data-testid="roadmap-collage-create-btn"
                            onClick={() => setActiveTab('collage')}
                            className="w-full py-2.5 px-4 rounded-xl font-bold text-xs bg-[#81B29A] text-[#171210] hover:bg-[#72A48B] transition cursor-pointer"
                          >
                            Create Collage
                          </button>
                        ) : (
                          <button
                            type="button"
                            data-testid="roadmap-collage-unlock-btn"
                            onClick={() => setShowPaywallModal(true)}
                            className="w-full py-2.5 px-4 rounded-xl font-bold text-xs bg-[#F4A261] text-white hover:bg-[#E58E49] transition cursor-pointer"
                          >
                            Unlock with Supporter Pack
                          </button>
                        )}
                      </div>
                    ) : (
                      <div className="pt-2 border-t border-[#F6ECE0] flex items-center gap-1.5 text-[11px] text-[#8C7A6B]">
                        <Award className="w-3.5 h-3.5 text-[#C86D28]" />
                        <span>
                          Supporters get 90-day early access at launch.
                        </span>
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          </div>
        )}

        {/* PROFILE & LEGAL v1.3 TAB */}
        {activeTab === 'profile' && (
          <div className="max-w-3xl mx-auto space-y-6">
            <div className="bg-white rounded-2xl border border-[#EFE3D5] p-6 flex flex-col sm:flex-row items-center justify-between gap-4">
              <div className="flex items-center gap-4">
                <img
                  src="/assets/avatars/01_cat_happy.png"
                  alt="Guardian Avatar"
                  className="w-16 h-16 rounded-full bg-[#FFF3E6] p-2 border-2 border-[#F4A261]"
                />
                <div>
                  <h2 className="font-serif-editorial text-xl font-bold text-[#2B211C]">
                    Hello, Cat Guardian
                  </h2>
                  <p className="text-xs text-[#7C6A5E]">
                    {cats.length} Cats • {memories.length} Memories •{' '}
                    {savedCollages.length} Saved Collages (100% Local)
                  </p>
                </div>
              </div>
              <button
                type="button"
                onClick={() => setShowPaywallModal(true)}
                className="px-4 py-2.5 rounded-xl text-xs font-bold bg-[#211A16] text-[#E0A94E] border border-[#E0A94E]/40 cursor-pointer"
              >
                {isSupporterActive
                  ? 'Supporter Pack Active'
                  : 'Explore Supporter Pack'}
              </button>
            </div>

            {/* Legal v1.3 & Release Metadata Section */}
            <div className="bg-white rounded-2xl border border-[#EFE3D5] p-6 space-y-4">
              <div className="flex items-center justify-between">
                <div>
                  <span className="text-[11px] font-extrabold uppercase tracking-wider text-[#C86D28]">
                    LEGAL VERSION 1.3 • EFFECTIVE DECEMBER 9, 2026
                  </span>
                  <h3 className="font-serif-editorial text-lg font-bold text-[#2B211C]">
                    In-App Legal & Privacy Documents
                  </h3>
                </div>
                <ShieldCheck className="w-5 h-5 text-[#81B29A]" />
              </div>
              <p className="text-xs text-[#6B5A4E] leading-relaxed">
                Updated for the December 9, 2026 (2026-12-09) release with
                truthful disclosures for Supporter Pack recurring subscriptions,
                RevenueCat entitlement validation, Google Play Billing, 90-day
                early access, and local Collage sandbox storage. Website files{' '}
                <code>/privacy.html</code> and <code>/terms.html</code> remain
                untouched until store publication.
              </p>
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
                <button
                  type="button"
                  data-testid="open-privacy-policy-btn"
                  onClick={() => setShowLegalModal('privacy')}
                  className="p-3.5 rounded-xl border border-[#EFE3D5] bg-[#FFF9F2] hover:bg-[#F5EBE0] text-left transition flex items-center justify-between cursor-pointer"
                >
                  <div>
                    <p className="text-xs font-bold text-[#2B211C]">
                      Privacy Policy
                    </p>
                    <p className="text-[11px] text-[#7C6A5E]">
                      v1.3 • 2026-12-09
                    </p>
                  </div>
                  <ChevronRight className="w-4 h-4 text-[#7C6A5E]" />
                </button>
                <button
                  type="button"
                  data-testid="open-terms-btn"
                  onClick={() => setShowLegalModal('terms')}
                  className="p-3.5 rounded-xl border border-[#EFE3D5] bg-[#FFF9F2] hover:bg-[#F5EBE0] text-left transition flex items-center justify-between cursor-pointer"
                >
                  <div>
                    <p className="text-xs font-bold text-[#2B211C]">
                      Terms of Service
                    </p>
                    <p className="text-[11px] text-[#7C6A5E]">
                      v1.3 • 2026-12-09
                    </p>
                  </div>
                  <ChevronRight className="w-4 h-4 text-[#7C6A5E]" />
                </button>
                <button
                  type="button"
                  onClick={() => setShowLegalModal('release_report')}
                  className="p-3.5 rounded-xl border border-[#E0A94E]/50 bg-[#211A16] text-[#F6EFE8] text-left transition flex items-center justify-between cursor-pointer"
                >
                  <div>
                    <p className="text-xs font-bold text-[#E0A94E]">
                      Release & Pricing Audit
                    </p>
                    <p className="text-[11px] text-[#C8B9AB]">
                      $4.99 vs $4.49 & QA
                    </p>
                  </div>
                  <ChevronRight className="w-4 h-4 text-[#E0A94E]" />
                </button>
              </div>
            </div>
          </div>
        )}
      </main>

      {/* Non-intrusive AdMob Banner Bar — strictly hidden for active Supporters and on Collage/Paywall */}
      {!isSupporterActive && activeTab === 'home' && (
        <aside
          data-testid="free-tier-ad-banner"
          className="bg-[#F4EAE0] border-t border-[#E5D5C5] px-4 py-2 text-center text-xs text-[#6B5A4E]"
        >
          <div className="max-w-6xl mx-auto flex items-center justify-between">
            <span>
              <strong>AdMob Banner (Free Tier)</strong> • UMP Consent Respected
              • 1:1 BannerAd Widget Ownership
            </span>
            <button
              type="button"
              onClick={() => setShowPaywallModal(true)}
              className="text-[#C86D28] font-bold hover:underline cursor-pointer"
            >
              Remove ads with Supporter Pack →
            </button>
          </div>
        </aside>
      )}

      {/* SUPPORTER PACK PAYWALL MODAL (Warm Dark Charcoal & Amber Gold Sanctuary) */}
      {showPaywallModal && (
        <div
          data-testid="supporter-paywall-modal"
          className="fixed inset-0 z-50 bg-black/70 backdrop-blur-xs flex items-center justify-center p-3 overflow-y-auto"
        >
          <div className="bg-[#191411] text-[#F6EFE8] border border-[#E0A94E]/40 rounded-3xl max-w-2xl w-full p-5 md:p-6 space-y-4 shadow-2xl my-auto max-h-[95vh] overflow-y-auto">
            {/* Section A — Hero Header */}
            <div className="flex items-start justify-between gap-4">
              <div className="space-y-2">
                <div className="flex flex-wrap items-center gap-2">
                  <span
                    data-testid="paywall-badge"
                    className="inline-flex items-center gap-1.5 px-3 py-1 rounded-md bg-[#E0A94E]/15 border border-[#E0A94E]/45 text-[#E0A94E] text-xs font-extrabold tracking-widest uppercase"
                  >
                    <Award className="w-3.5 h-3.5" />
                    SUPPORTER PACK
                  </span>
                  {isSupporterActive && (
                    <span className="px-2.5 py-1 rounded-md bg-[#81B29A]/20 text-[#81B29A] text-xs font-bold">
                      Active Supporter
                    </span>
                  )}
                </div>
                <h2 className="font-serif-editorial text-2xl md:text-3xl font-bold text-[#F6EFE8]">
                  Support the stories. Unlock more memories.
                </h2>
                <p className="text-xs md:text-sm text-[#C8B9AB] leading-relaxed">
                  Enjoy a completely ad-free sanctuary and get 90-day early
                  access to every new creative feature we craft for your cats.
                </p>
              </div>
              <button
                type="button"
                data-testid="close-paywall-btn"
                onClick={() => setShowPaywallModal(false)}
                className="p-2 rounded-xl bg-[#27201B] text-[#C8B9AB] hover:text-white cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            {/* Section B — Value Stack */}
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              {[
                {
                  title: 'Completely Ad-Free Experience',
                  desc: 'Zero banner or interstitial ads anywhere in Meowoirs while active.',
                },
                {
                  title: 'Immediate Access to Memory Collage',
                  desc: 'Unlock all 9 multi-photo collage layouts during the 90-day early-access window.',
                },
                {
                  title: '90-Day Early Access to All New Features',
                  desc: 'Try every newly launched creative tool 90 days before public free release.',
                },
                {
                  title: 'Your Memories Are Always Preserved',
                  desc: 'If a subscription expires, your cats, memories, photos, and collages are never deleted.',
                },
              ].map((b) => (
                <div
                  key={b.title}
                  className="p-3.5 rounded-2xl bg-[#251E19] border border-[#382D26] space-y-1"
                >
                  <div className="flex items-center gap-2 text-[#E0A94E] font-bold text-xs">
                    <Check className="w-4 h-4 shrink-0" />
                    <span>{b.title}</span>
                  </div>
                  <p className="text-[11px] text-[#C8B9AB] pl-6">{b.desc}</p>
                </div>
              ))}
            </div>

            {/* Section C — How 90-Day Early Access Works */}
            <div className="p-4 rounded-2xl bg-[#251E19] border border-[#E0A94E]/30 space-y-2">
              <p className="text-xs font-extrabold uppercase tracking-wider text-[#E0A94E]">
                How 90-Day Early Access Works
              </p>
              <ul className="text-xs text-[#C8B9AB] space-y-1">
                <li>
                  • <strong>Day 0:</strong> New features launch immediately for
                  Supporter Pack members.
                </li>
                <li>
                  • <strong>Days 1–89:</strong> Supporters enjoy full access
                  while free users see a live unlock countdown.
                </li>
                <li>
                  • <strong>Day 90+:</strong> The feature unlocks permanently
                  and becomes free for all Meowoirs users.
                </li>
              </ul>
            </div>

            {/* Section D — Package Selection Cards */}
            <div className="space-y-3">
              <div className="flex items-center justify-between">
                <h3 className="text-sm font-bold text-[#F6EFE8]">
                  Choose Your Supporter Plan (RevenueCat Offerings)
                </h3>
                <label className="flex items-center gap-1.5 text-[11px] text-[#C8B9AB] cursor-pointer">
                  <input
                    type="checkbox"
                    data-testid="toggle-trial-eligibility"
                    checked={isTrialEligible}
                    onChange={(e) => setIsTrialEligible(e.target.checked)}
                    className="accent-[#E0A94E]"
                  />
                  Simulate Store 3-Day Trial Eligible
                </label>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
                {SUPPORTER_OFFERINGS.map((pkg) => {
                  const effectivePkg = {
                    ...pkg,
                    isTrialEligible:
                      pkg.tier === 'monthly' ? isTrialEligible : false,
                  };
                  const showTrial = isEligibleForFreeTrialDisplay(effectivePkg);
                  const isSelected = selectedPackageId === pkg.packageId;

                  return (
                    <button
                      key={pkg.packageId}
                      type="button"
                      data-testid={`package-card-${pkg.tier}`}
                      onClick={() => setSelectedPackageId(pkg.packageId)}
                      className={`p-4 rounded-2xl text-left border transition flex flex-col justify-between cursor-pointer ${
                        isSelected
                          ? 'bg-[#2E241D] border-[#E0A94E] ring-1 ring-[#E0A94E]'
                          : 'bg-[#231B16] border-[#382D26] hover:bg-[#2A211B]'
                      }`}
                    >
                      <div className="space-y-1.5">
                        <div className="flex items-center justify-between gap-1">
                          <span className="text-xs font-bold text-[#F6EFE8]">
                            {pkg.title}
                          </span>
                          {showTrial && (
                            <span
                              data-testid="monthly-free-trial-badge"
                              className="px-2 py-0.5 rounded text-[10px] font-extrabold bg-[#81B29A]/25 text-[#81B29A]"
                            >
                              3-Day Free Trial
                            </span>
                          )}
                        </div>
                        <p className="text-xl font-extrabold text-[#E0A94E]">
                          {pkg.localizedPriceString}
                        </p>
                      </div>
                      <p className="text-[11px] text-[#C8B9AB] mt-2">
                        {pkg.billingLabel}
                      </p>
                    </button>
                  );
                })}
              </div>
              <p className="text-[11px] text-[#9A8B7E]">
                Subscriptions renew automatically unless canceled at least 24
                hours before the end of the current period in Google Play.
              </p>
            </div>

            {paywallFeedback && (
              <div
                data-testid="paywall-feedback-banner"
                className="p-3 rounded-xl bg-[#81B29A]/20 border border-[#81B29A]/40 text-xs text-[#F6EFE8] font-medium"
              >
                {paywallFeedback}
              </div>
            )}

            {/* Section E & F — Primary CTA & Restore / Legal */}
            <div className="space-y-3">
              <button
                type="button"
                data-testid="paywall-subscribe-cta"
                onClick={() => {
                  setIsSupporterActive(true);
                  setPaywallFeedback(
                    'Welcome to the Supporter Pack! Entitlement "premium" is now active, ads are disabled, and Memory Collage is unlocked.',
                  );
                }}
                className="w-full py-3.5 px-6 rounded-xl font-extrabold text-sm bg-[#E0A94E] text-[#191411] hover:bg-[#E8B763] transition cursor-pointer"
              >
                {isSupporterActive
                  ? 'Supporter Pack Active'
                  : 'Become a Supporter'}
              </button>

              <div className="flex flex-wrap items-center justify-center gap-4 text-xs text-[#C8B9AB]">
                <button
                  type="button"
                  data-testid="paywall-restore-btn"
                  onClick={() => {
                    setIsSupporterActive(true);
                    setPaywallFeedback(
                      'Your Supporter Pack membership ("premium" entitlement) has been restored.',
                    );
                  }}
                  className="hover:text-white underline cursor-pointer"
                >
                  Restore Purchases
                </button>
                <span>•</span>
                <button
                  type="button"
                  onClick={() => {
                    setShowPaywallModal(false);
                    setShowLegalModal('privacy');
                  }}
                  className="hover:text-white underline cursor-pointer"
                >
                  Privacy Policy (v1.3)
                </button>
                <span>•</span>
                <button
                  type="button"
                  onClick={() => {
                    setShowPaywallModal(false);
                    setShowLegalModal('terms');
                  }}
                  className="hover:text-white underline cursor-pointer"
                >
                  Terms of Service (v1.3)
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* LEGAL v1.3 & RELEASE REPORT MODAL */}
      {showLegalModal && (
        <div
          data-testid="legal-modal"
          className="fixed inset-0 z-50 bg-black/65 backdrop-blur-xs flex items-center justify-center p-4"
        >
          <div className="bg-white text-[#2B211C] rounded-3xl max-w-2xl w-full p-6 md:p-8 space-y-4 shadow-2xl max-h-[88vh] overflow-y-auto">
            <div className="flex items-center justify-between border-b border-[#EFE3D5] pb-3">
              <div>
                <span className="text-[11px] font-extrabold uppercase tracking-wider text-[#C86D28]">
                  Version 1.3 • Effective Date: December 9, 2026 (2026-12-09)
                </span>
                <h2 className="font-serif-editorial text-2xl font-bold">
                  {showLegalModal === 'privacy'
                    ? 'MEOWOIRS PRIVACY POLICY (v1.3)'
                    : showLegalModal === 'terms'
                      ? 'MEOWOIRS TERMS OF SERVICE (v1.3)'
                      : 'DECEMBER 9, 2026 RELEASE & PRICING AUDIT'}
                </h2>
              </div>
              <button
                type="button"
                data-testid="close-legal-modal-btn"
                onClick={() => setShowLegalModal(null)}
                className="p-2 rounded-xl bg-[#F5EBE0] text-[#5A493E] cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            {showLegalModal === 'privacy' && (
              <div className="text-xs text-[#4A3B31] space-y-3 leading-relaxed">
                <p>
                  <strong>Developer / Operator:</strong> LIMANEX (Country:
                  Türkiye) • <strong>Contact:</strong>{' '}
                  limanexsoftware@outlook.com
                </p>
                <p>
                  <strong>Version:</strong> 1.3 •{' '}
                  <strong>Effective Date:</strong> December 9, 2026 (2026-12-09)
                  • <strong>Last Updated:</strong> December 9, 2026 (2026-12-09)
                </p>
                <p>
                  <strong>1. Local-First Storage & Memory Collages:</strong> All
                  cat profiles, memories, mood reflections, and rendered collage
                  PNGs are stored exclusively on your device inside local SQLite
                  (Drift) and the app-owned <code>collages/</code> sandbox.
                  Deleting a saved collage removes only the app-owned collage
                  file and never deletes original photos from your gallery.
                </p>
                <p>
                  <strong>2. Subscriptions, Google Play Billing & RevenueCat:</strong>{' '}
                  Optional Supporter Pack subscriptions are processed by Google
                  Play Billing and verified via RevenueCat (internal entitlement{' '}
                  <code>premium</code>). Neither LIMANEX nor RevenueCat receives
                  your payment card numbers or your local cat journal photos and
                  notes.
                </p>
                <p>
                  <strong>3. Advertising & UMP Consent:</strong> Free-tier users
                  receive non-intrusive ads via Google AdMob (App ID:{' '}
                  <code>ca-app-pub-5877011177866406~4355156867</code>) governed
                  by Google UMP consent. Active Supporter Pack members receive
                  zero ads.
                </p>
              </div>
            )}

            {showLegalModal === 'terms' && (
              <div className="text-xs text-[#4A3B31] space-y-3 leading-relaxed">
                <p>
                  <strong>Version:</strong> 1.3 •{' '}
                  <strong>Effective Date:</strong> December 9, 2026 (2026-12-09)
                </p>
                <p>
                  <strong>1. Supporter Pack & 90-Day Early-Access Rule:</strong>{' '}
                  Active Supporter Pack members receive an ad-free experience
                  and immediate access to newly launched features during their
                  first 90 calendar days (including Memory Collage, launched
                  December 9, 2026). After 90 days (March 9, 2027 for Memory
                  Collage), the feature unlocks permanently for all users for
                  free.
                </p>
                <p>
                  <strong>2. Content Preservation Upon Expiration:</strong> If a
                  Supporter Pack subscription expires or is canceled, ad-free
                  status and active early-access locks revert to free-tier
                  rules, but all previously created cats, memories, photos, and
                  saved collages remain preserved on your device.
                </p>
              </div>
            )}

            {showLegalModal === 'release_report' && (
              <div className="text-xs text-[#4A3B31] space-y-3 leading-relaxed">
                <p>
                  <strong>Pricing Recommendation ($4.99 vs $4.49/mo):</strong>{' '}
                  Keep <strong>$4.99/month</strong> as the primary monthly anchor
                  because it preserves existing package parity with 3-Month
                  ($13.50 = $4.50/mo, 10% savings) and 6-Month ($26.00 =
                  $4.33/mo, 13% savings). Switching Monthly to $4.49/mo would
                  invert the 3-month tier ($4.50/mo &gt; $4.49/mo).
                </p>
                <p>
                  <strong>Version Bump:</strong> Updated from{' '}
                  <code>0.1.4+6</code> to <code>0.2.0+7</code>.
                </p>
                <p>
                  <strong>Manual Store Checklist:</strong> Configure{' '}
                  <code>REVENUECAT_ANDROID_API_KEY</code> via{' '}
                  <code>--dart-define</code> and map Google Play products (
                  <code>meowoirs_supporter_monthly</code>,{' '}
                  <code>meowoirs_supporter_3m</code>,{' '}
                  <code>meowoirs_supporter_6m</code>) to RevenueCat entitlement{' '}
                  <code>premium</code>.
                </p>
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
