import 'dart:io';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/meowoirs_theme.dart';
import '../../data/models/cat.dart';
import '../../data/models/user_profile.dart';
import '../../data/providers/database_provider.dart';
import '../../domain/early_access/early_access_engine.dart';
import '../../domain/early_access/feature_access_metadata.dart';
import '../../domain/early_access/feature_registry.dart';
import '../../domain/story/story_metrics.dart';
import '../../domain/story/story_metrics_calculator.dart';
import '../../services/subscription/supporter_membership_models.dart';
import '../../services/subscription/supporter_membership_service.dart';
import '../../widgets/meowoirs_card.dart';
import '../../widgets/subtle_motion.dart';
import '../collage/collage_screen.dart';
import '../supporter/supporter_paywall_screen.dart';
import 'coming_soon_screen.dart';
import 'limanex_apps_showcase_screen.dart';
import 'profile_avatars.dart';

/// ProfileScreen: User identity, favorite cat, story preview, settings link.
/// Direct parity with ProfileScreen.kt.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onNavigateToSettings,
    required this.onNavigateToMyStory,
    required this.onNavigateToAddCat,
    required this.onNavigateToCatDetail,
    this.onNavigateToOtherApps,
    this.onNavigateToComingSoon,
    this.onNavigateToSupporterPack,
    this.onNavigateToCollage,
  });

  final VoidCallback onNavigateToSettings;
  final VoidCallback onNavigateToMyStory;
  final VoidCallback onNavigateToAddCat;
  final ValueChanged<String> onNavigateToCatDetail;
  final VoidCallback? onNavigateToOtherApps;
  final VoidCallback? onNavigateToComingSoon;
  final VoidCallback? onNavigateToSupporterPack;
  final VoidCallback? onNavigateToCollage;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isNavigating = false;

  void _runGuardedNavigation(VoidCallback action) {
    if (_isNavigating) return;
    _isNavigating = true;
    action();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _isNavigating = false;
      }
    });
  }

  void _handleNavigateToOtherApps() {
    _runGuardedNavigation(() {
      if (widget.onNavigateToOtherApps != null) {
        widget.onNavigateToOtherApps!();
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (routeContext) => LimanexAppsShowcaseScreen(
            onBack: () => Navigator.of(routeContext).pop(),
          ),
        ),
      );
    });
  }

  void _handleNavigateToComingSoon() {
    _runGuardedNavigation(() {
      if (widget.onNavigateToComingSoon != null) {
        widget.onNavigateToComingSoon!();
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (routeContext) => ComingSoonScreen(
            onBack: () => Navigator.of(routeContext).pop(),
          ),
        ),
      );
    });
  }

  void _handleNavigateToSupporterPack() {
    _runGuardedNavigation(() {
      if (widget.onNavigateToSupporterPack != null) {
        widget.onNavigateToSupporterPack!();
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (routeContext) => SupporterPaywallScreen(
            onBack: () => Navigator.of(routeContext).pop(),
          ),
        ),
      );
    });
  }

  void _handleNavigateToCollage() {
    _runGuardedNavigation(() {
      if (widget.onNavigateToCollage != null) {
        widget.onNavigateToCollage!();
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (routeContext) => CollageScreen(
            onBack: () => Navigator.of(routeContext).pop(),
          ),
        ),
      );
    });
  }

  void _showEditProfileDialog(UserProfile profile) {
    showDialog(
      context: context,
      builder: (context) => _EditProfileDialog(
        initialNickname: profile.nickname,
        initialAvatarId: profile.avatarId,
        onSave: (newNickname, newAvatarId) async {
          final prefs = ref.read(preferencesRepositoryProvider);
          await prefs.setUserProfile(
            profile.copyWith(
              nickname: newNickname,
              avatarId: newAvatarId,
            ),
          );
        },
      ),
    );
  }

  void _showFavoriteCatPicker(List<Cat> cats, String? favoriteCatId) {
    showDialog(
      context: context,
      builder: (context) => _FavoriteCatPickerDialog(
        cats: cats,
        selectedCatId: favoriteCatId,
        onSelectCat: (catId) async {
          final prefs = ref.read(preferencesRepositoryProvider);
          final current = prefs.userProfile;
          await prefs.setUserProfile(current.copyWith(favoriteCatId: catId));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileStreamProvider);
    final catsAsync = ref.watch(catsStreamProvider);
    final memoriesAsync = ref.watch(allMemoriesStreamProvider);

    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;

    final profile = profileAsync.value ?? const UserProfile();
    final cats = catsAsync.value ?? [];
    final memories = memoriesAsync.value ?? [];

    final favoriteCat =
        cats.firstWhereOrNull((c) => c.id == profile.favoriteCatId);
    final storyMetrics = StoryMetricsCalculator.calculate(cats, memories);

    return Scaffold(
      backgroundColor: colors.cream,
      body: SafeArea(
        child: SubtleContentEntrance(
          child: ListView(
            padding: EdgeInsets.only(
              left: spacing.medium,
              right: spacing.medium,
              top: spacing.medium,
              bottom: 100, // Clearance
            ),
            children: [
              // 1. Header Card (Avatar, Nickname, Edit Button)
              _ProfileHeaderCard(
                nickname: profile.nickname,
                avatarId: profile.avatarId,
                onEditProfile: () => _showEditProfileDialog(profile),
              ),
              SizedBox(height: spacing.large),

              // 2. Favorite Cat Section
              _FavoriteCatSection(
                favoriteCat: favoriteCat,
                hasCats: cats.isNotEmpty,
                onChangeFavorite: () =>
                    _showFavoriteCatPicker(cats, profile.favoriteCatId),
                onAddCat: widget.onNavigateToAddCat,
                onCatClick: widget.onNavigateToCatDetail,
              ),
              SizedBox(height: spacing.large),

              // 3. My Story Section
              _MyStorySection(
                metrics: storyMetrics,
                onViewFullStory: widget.onNavigateToMyStory,
              ),
              SizedBox(height: spacing.large),

              // 4. Settings Entry Card
              _SettingsEntryCard(
                onNavigateToSettings: () =>
                    _runGuardedNavigation(widget.onNavigateToSettings),
              ),
              SizedBox(height: spacing.medium),

              // 5. Button 1 — Try Our Other Apps (LIMANEX Showcase)
              _TryOtherAppsEntryCard(
                key: const Key('profile_try_other_apps_button'),
                onTap: _handleNavigateToOtherApps,
              ),
              SizedBox(height: spacing.medium),

              // 6. Button 2 — Coming Soon
              _ComingSoonEntryCard(
                key: const Key('profile_coming_soon_button'),
                onTap: _handleNavigateToComingSoon,
              ),
              SizedBox(height: spacing.medium),

              // 7. Supporter Pack Membership Card
              _SupporterPackEntryCard(
                key: const Key('profile_supporter_pack_button'),
                onTap: _handleNavigateToSupporterPack,
              ),
              SizedBox(height: spacing.medium),

              // 8. Memory Collage Feature Card (90-Day Early Access)
              _CollageEntryCard(
                key: const Key('profile_collage_button'),
                onTap: _handleNavigateToCollage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.nickname,
    required this.avatarId,
    required this.onEditProfile,
  });

  final String nickname;
  final String avatarId;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);
    final avatar = ProfileAvatars.getById(avatarId);

    final displayName = nickname.trim().isNotEmpty
        ? '${l10n.profileGreetingPrefix}, $nickname'
        : l10n.profileDefaultTitle;

    return MeowoirsCard(
      shape: shapes.largeShape,
      padding: EdgeInsets.all(spacing.large),
      child: Column(
        children: [
          // Avatar
          Semantics(
            button: true,
            label: l10n.profileSelectAvatar,
            child: GestureDetector(
              onTap: onEditProfile,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: avatar.backgroundColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.orange,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colors.orange.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: avatar.buildAvatar(size: 72),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: colors.orange,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.cardBackground, width: 2),
                    ),
                    child: const Icon(
                      Icons.edit,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: spacing.medium),

          Semantics(
            header: true,
            child: Text(
              displayName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: spacing.extraSmall),

          Text(
            l10n.profileSubtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: spacing.medium),

          OutlinedButton.icon(
            onPressed: onEditProfile,
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.textPrimary,
              side: BorderSide(color: colors.cardBorder),
              shape: RoundedRectangleBorder(
                borderRadius: shapes.mediumRadius,
              ),
              minimumSize: const Size(120, 44),
            ),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(l10n.profileEditButton),
          ),
        ],
      ),
    );
  }
}

class _FavoriteCatSection extends StatelessWidget {
  const _FavoriteCatSection({
    required this.favoriteCat,
    required this.hasCats,
    required this.onChangeFavorite,
    required this.onAddCat,
    required this.onCatClick,
  });

  final Cat? favoriteCat;
  final bool hasCats;
  final VoidCallback onChangeFavorite;
  final VoidCallback onAddCat;
  final ValueChanged<String> onCatClick;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.favoriteCatSectionTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
          ),
        ),
        SizedBox(height: spacing.small),

        MeowoirsCard(
          shape: shapes.largeShape,
          padding: EdgeInsets.all(spacing.medium),
          child: Builder(
            builder: (context) {
              if (favoriteCat != null) {
                final typeLabel = favoriteCat!.type == CatType.home
                    ? l10n.statHome
                    : l10n.statStreet;
                return InkWell(
                  onTap: () => onCatClick(favoriteCat!.id),
                  borderRadius: shapes.largeRadius,
                  child: Row(
                    children: [
                      // Photo
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: colors.accentSageContainer,
                          shape: BoxShape.circle,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: favoriteCat!.photoUri != null &&
                                favoriteCat!.photoUri!.isNotEmpty
                            ? _buildImage(favoriteCat!.photoUri!)
                            : Icon(Icons.pets_outlined,
                                size: 32, color: colors.sage),
                      ),
                      SizedBox(width: spacing.medium),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  favoriteCat!.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: colors.textPrimary,
                                      ),
                                ),
                                SizedBox(width: spacing.extraSmall),
                                Icon(Icons.favorite,
                                    size: 16, color: colors.orange),
                              ],
                            ),
                            SizedBox(height: spacing.extraSmall),
                            Text(
                              typeLabel,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),

                      TextButton(
                        onPressed: onChangeFavorite,
                        child: Text(
                          l10n.favoriteCatChangeButton,
                          style: TextStyle(color: colors.orange),
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (hasCats) {
                return Padding(
                  padding: EdgeInsets.all(spacing.small),
                  child: Column(
                    children: [
                      Text(
                        l10n.favoriteCatNoneSelected,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: spacing.small),
                      ElevatedButton(
                        onPressed: onChangeFavorite,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: shapes.mediumRadius,
                          ),
                        ),
                        child: Text(l10n.favoriteCatSelectButton),
                      ),
                    ],
                  ),
                );
              }

              return Padding(
                padding: EdgeInsets.all(spacing.small),
                child: Column(
                  children: [
                    Text(
                      l10n.favoriteCatEmptyTitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.textSecondary,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: spacing.small),
                    ElevatedButton(
                      onPressed: onAddCat,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: shapes.mediumRadius,
                        ),
                      ),
                      child: Text(l10n.favoriteCatEmptyCta),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildImage(String uri) {
    try {
      if (uri.startsWith('http://') || uri.startsWith('https://')) {
        return Image.network(
          uri,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.pets_outlined, size: 32),
        );
      }
      final file = File(uri);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.pets_outlined, size: 32),
        );
      }
    } catch (_) {}
    return const Icon(Icons.pets_outlined, size: 32);
  }
}

class _MyStorySection extends StatelessWidget {
  const _MyStorySection({
    required this.metrics,
    required this.onViewFullStory,
  });

  final StoryMetrics metrics;
  final VoidCallback onViewFullStory;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.myStorySectionTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
          ),
        ),
        SizedBox(height: spacing.small),

        MeowoirsCard(
          shape: shapes.largeShape,
          padding: EdgeInsets.all(spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Builder(builder: (context) {
                final narrative = metrics.getLocalizedNarrative(l10n);
                if (narrative.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: EdgeInsets.only(bottom: spacing.medium),
                  child: Text(
                    narrative,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.textPrimary,
                          height: 1.5,
                        ),
                  ),
                );
              }),

              // 4 Stat boxes
              Row(
                children: [
                  Expanded(
                    child: _StatBox(
                        label: l10n.statCats, value: '${metrics.totalCats}'),
                  ),
                  SizedBox(width: spacing.small),
                  Expanded(
                    child: _StatBox(
                        label: l10n.statMemories,
                        value: '${metrics.totalMemories}'),
                  ),
                  SizedBox(width: spacing.small),
                  Expanded(
                    child: _StatBox(
                        label: l10n.statHome,
                        value: '${metrics.homeCatsCount}'),
                  ),
                  SizedBox(width: spacing.small),
                  Expanded(
                    child: _StatBox(
                        label: l10n.statStreet,
                        value: '${metrics.streetCatsCount}'),
                  ),
                ],
              ),
              SizedBox(height: spacing.medium),

              Divider(color: colors.cardBorder),

              InkWell(
                onTap: onViewFullStory,
                borderRadius: shapes.mediumRadius,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: spacing.small),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome_outlined,
                              size: 20, color: colors.orange),
                          SizedBox(width: spacing.small),
                          Text(
                            l10n.myStoryViewAll,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.orange,
                                ),
                          ),
                        ],
                      ),
                      Icon(Icons.arrow_forward_ios,
                          size: 16, color: colors.orange),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: colors.accentOrangeContainer.withValues(alpha: 0.3),
        borderRadius: shapes.smallRadius,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.orange,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

class _SettingsEntryCard extends StatelessWidget {
  const _SettingsEntryCard({required this.onNavigateToSettings});

  final VoidCallback onNavigateToSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    return Semantics(
      button: true,
      label: l10n.profileSettingsButton,
      child: MeowoirsCard(
        shape: shapes.largeShape,
        padding: EdgeInsets.symmetric(
          horizontal: spacing.medium,
          vertical: spacing.small,
        ),
        child: InkWell(
          onTap: onNavigateToSettings,
          borderRadius: shapes.largeRadius,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.small),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.settings_outlined,
                        size: 24, color: colors.textPrimary),
                    SizedBox(width: spacing.medium),
                    Text(
                      l10n.profileSettingsButton,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: colors.textPrimary,
                          ),
                    ),
                  ],
                ),
                Icon(Icons.arrow_forward_ios,
                    size: 16, color: colors.textTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TryOtherAppsEntryCard extends StatelessWidget {
  const _TryOtherAppsEntryCard({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    return Semantics(
      button: true,
      label: '${l10n.profileTryOtherAppsTitle}. ${l10n.profileTryOtherAppsSubtitle}',
      child: MeowoirsCard(
        shape: shapes.largeShape,
        backgroundColor: colors.cardBackground,
        borderColor: colors.orange.withValues(alpha: 0.28),
        padding: EdgeInsets.symmetric(
          horizontal: spacing.medium,
          vertical: spacing.small,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: shapes.largeRadius,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.small),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.accentOrangeContainer,
                    borderRadius: shapes.mediumRadius,
                  ),
                  child: Icon(
                    Icons.apps_rounded,
                    size: 24,
                    color: colors.orange,
                  ),
                ),
                SizedBox(width: spacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.profileTryOtherAppsTitle,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.profileTryOtherAppsSubtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: spacing.small),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: colors.orange,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ComingSoonEntryCard extends StatelessWidget {
  const _ComingSoonEntryCard({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    return Semantics(
      button: true,
      label: '${l10n.profileComingSoonTitle}. ${l10n.profileComingSoonSubtitle}',
      child: MeowoirsCard(
        shape: shapes.largeShape,
        backgroundColor: colors.cardBackground,
        borderColor: colors.lavender.withValues(alpha: 0.35),
        padding: EdgeInsets.symmetric(
          horizontal: spacing.medium,
          vertical: spacing.small,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: shapes.largeRadius,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.small),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.accentLavenderContainer,
                    borderRadius: shapes.mediumRadius,
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 24,
                    color: colors.lavender,
                  ),
                ),
                SizedBox(width: spacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.profileComingSoonTitle,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.profileComingSoonSubtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: spacing.small),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: colors.lavender,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SupporterPackEntryCard extends StatelessWidget {
  const _SupporterPackEntryCard({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    return StreamBuilder<SupporterMembershipState>(
      stream: SupporterMembershipService.instance.stateStream,
      initialData: SupporterMembershipService.instance.state,
      builder: (context, snapshot) {
        final isActive = snapshot.data?.isSupporterActive ?? false;

        return Semantics(
          button: true,
          label: '${l10n.supporterPackBadge}. ${l10n.supporterCoreMessage}',
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF231C18),
                  Color(0xFF2E241E),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: shapes.largeRadius,
              border: Border.all(
                color: const Color(0xFFE0A94E).withValues(alpha: 0.45),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: shapes.largeRadius,
                child: Padding(
                  padding: EdgeInsets.all(spacing.medium),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFFE0A94E).withValues(alpha: 0.16),
                          borderRadius: shapes.mediumRadius,
                        ),
                        child: const Icon(
                          Icons.workspace_premium_rounded,
                          size: 24,
                          color: Color(0xFFE0A94E),
                        ),
                      ),
                      SizedBox(width: spacing.medium),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    l10n.supporterPackBadge,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.9,
                                      color: Color(0xFFE0A94E),
                                    ),
                                  ),
                                ),
                                if (isActive) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF81B29A)
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      l10n.supporterStatusActive,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF81B29A),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.supporterCoreMessage,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFFF6EFE8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: spacing.small),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Color(0xFFE0A94E),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CollageEntryCard extends StatelessWidget {
  const _CollageEntryCard({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;
  static const EarlyAccessEngine _engine = EarlyAccessEngine();

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    return StreamBuilder<SupporterMembershipState>(
      stream: SupporterMembershipService.instance.stateStream,
      initialData: SupporterMembershipService.instance.state,
      builder: (context, snapshot) {
        final isSupporter = snapshot.data?.isSupporterActive ?? false;
        final evaluation = _engine.evaluate(
          feature: MeowoirsFeatureRegistry.collageFeature,
          hasSupporterEntitlement: isSupporter,
        );

        final isEarlyAccessLocked = evaluation.visibilityStatus ==
            FeatureVisibilityStatus.supporterEarlyAccess;

        return Semantics(
          button: true,
          label: '${l10n.comingSoonFeature1Title}. ${l10n.collageMarketingSubtitle}',
          child: MeowoirsCard(
            shape: shapes.largeShape,
            backgroundColor: colors.cardBackground,
            borderColor: colors.orange.withValues(alpha: 0.35),
            padding: EdgeInsets.symmetric(
              horizontal: spacing.medium,
              vertical: spacing.small,
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: shapes.largeRadius,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: spacing.small),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.accentOrangeContainer,
                        borderRadius: shapes.mediumRadius,
                      ),
                      child: Icon(
                        Icons.auto_awesome_mosaic_rounded,
                        size: 24,
                        color: colors.orange,
                      ),
                    ),
                    SizedBox(width: spacing.medium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                l10n.comingSoonFeature1Title,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isEarlyAccessLocked
                                      ? colors.accentOrangeContainer
                                      : colors.accentSageContainer,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  isEarlyAccessLocked
                                      ? l10n.badgeSupporterEarlyAccess
                                      : l10n.badgeAvailableNow,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: isEarlyAccessLocked
                                        ? colors.orange
                                        : colors.sage,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isEarlyAccessLocked
                                ? l10n.earlyAccessCountdownDays(
                                    evaluation.remainingDays,
                                  )
                                : l10n.collageMarketingSubtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: colors.textSecondary,
                                ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: spacing.small),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: colors.orange,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.initialNickname,
    required this.initialAvatarId,
    required this.onSave,
  });

  final String initialNickname;
  final String initialAvatarId;
  final void Function(String nickname, String avatarId) onSave;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _controller;
  late String _selectedAvatarId;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNickname);
    _selectedAvatarId = widget.initialAvatarId;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAvatarItem(
    AvatarItem avatar,
    MeowoirsColors colors,
    AppLocalizations l10n,
  ) {
    final isSelected = avatar.id == _selectedAvatarId;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: isSelected,
      button: true,
      label: avatar.localizedName(l10n),
      child: InkResponse(
        onTap: () => setState(() => _selectedAvatarId = avatar.id),
        radius: 24,
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: avatar.backgroundColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? colors.orange : colors.cardBorder,
              width: isSelected ? 2.5 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: colors.orange.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: ClipOval(
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: avatar.buildAvatar(size: 32),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(l10n.profileEditDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              maxLength: 30,
              decoration: InputDecoration(
                labelText: l10n.profileNicknameLabel,
                hintText: l10n.profileNicknamePlaceholder,
              ),
            ),
            SizedBox(height: spacing.medium),

            Text(
              l10n.profileSelectAvatar,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: spacing.small),

            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (int i = 0; i < 5; i++)
                      _buildAvatarItem(ProfileAvatars.all[i], colors, l10n),
                  ],
                ),
                SizedBox(height: spacing.small),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (int i = 5; i < 10; i++)
                      _buildAvatarItem(ProfileAvatars.all[i], colors, l10n),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.profileCancel),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.orange,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: shapes.mediumRadius,
            ),
          ),
          onPressed: () {
            widget.onSave(_controller.text.trim(), _selectedAvatarId);
            Navigator.of(context).pop();
          },
          child: Text(l10n.profileSave),
        ),
      ],
    );
  }
}

class _FavoriteCatPickerDialog extends StatelessWidget {
  const _FavoriteCatPickerDialog({
    required this.cats,
    required this.selectedCatId,
    required this.onSelectCat,
  });

  final List<Cat> cats;
  final String? selectedCatId;
  final ValueChanged<String> onSelectCat;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.favoriteCatDialogTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: cats.length,
          itemBuilder: (context, index) {
            final cat = cats[index];
            final isSelected = cat.id == selectedCatId;

            return Semantics(
              selected: isSelected,
              button: true,
              child: ListTile(
                leading: Icon(Icons.pets_outlined,
                    color: isSelected ? colors.orange : colors.textSecondary),
                title: Text(
                  cat.name,
                  style: TextStyle(
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? colors.orange : colors.textPrimary,
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check, color: colors.orange)
                    : null,
                onTap: () {
                  onSelectCat(cat.id);
                  Navigator.of(context).pop();
                },
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.profileCancel),
        ),
      ],
    );
  }
}
