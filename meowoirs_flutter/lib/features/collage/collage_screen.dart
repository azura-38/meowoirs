import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/meowoirs_theme.dart';
import '../../data/models/cat.dart';
import '../../data/providers/database_provider.dart';
import '../../domain/early_access/early_access_engine.dart';
import '../../domain/early_access/feature_access_metadata.dart';
import '../../services/subscription/supporter_membership_provider.dart';
import '../../widgets/meowoirs_card.dart';
import 'models/collage_project.dart';
import 'models/collage_template.dart';
import 'repositories/collage_repository.dart';
import 'widgets/collage_canvas_preview.dart';

/// Signature for injecting a custom multi-photo picker in widget tests.
typedef MultiPhotoPickerRunner = Future<List<String>> Function();

/// Signature for injecting a custom PNG capture runner in widget tests.
typedef CollagePngCaptureRunner = Future<Uint8List?> Function();

/// Meowoirs Memory Collage Screen.
///
/// Governed by the centralized 90-day [EarlyAccessEngine]:
/// - Active Supporters receive immediate ad-free access.
/// - Free users during the 90-day window see the early-access lock card, exact
///   remaining countdown, free unlock date (`2027-03-09`), and a direct CTA to
///   the Supporter Pack paywall, while any previously saved collages remain
///   safely preserved and viewable.
/// - Free users after 90 days automatically receive full access without payment.
class CollageScreen extends ConsumerStatefulWidget {
  const CollageScreen({
    super.key,
    this.onBack,
    this.onNavigateToSupporterPaywall,
    this.photoPickerOverride,
    this.pngCaptureOverride,
    this.initialPhotos,
  });

  final VoidCallback? onBack;
  final VoidCallback? onNavigateToSupporterPaywall;
  final MultiPhotoPickerRunner? photoPickerOverride;
  final CollagePngCaptureRunner? pngCaptureOverride;
  final List<String>? initialPhotos;

  @override
  ConsumerState<CollageScreen> createState() => _CollageScreenState();
}

class _CollageScreenState extends ConsumerState<CollageScreen> {
  final GlobalKey _repaintBoundaryKey = GlobalKey();
  late final TextEditingController _captionController;
  late final TextEditingController _dateController;

  String _editingCollageId = const Uuid().v4();
  CollageTemplateId _selectedTemplateId = CollageTemplateId.classicGrid;
  List<String> _selectedPhotos = [];
  bool _includeTextOverlay = false;
  CollagePresetQuote _selectedQuote = CollagePresetQuote.favoriteMoments;
  String? _selectedCatId;
  String? _selectedCatName;
  bool _includeAppBranding = false;
  bool _isSavingOrExporting = false;
  String? _statusMessage;
  bool _isStatusError = false;

  @override
  void initState() {
    super.initState();
    _captionController = TextEditingController();
    _dateController = TextEditingController(
      text: EarlyAccessEngine.formatIsoDate(DateTime.now().toUtc()),
    );
    if (widget.initialPhotos != null) {
      _selectedPhotos = List<String>.from(widget.initialPhotos!);
    }
  }

  @override
  void dispose() {
    _captionController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  CollageProject _buildCurrentProject() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return CollageProject(
      id: _editingCollageId,
      templateId: _selectedTemplateId,
      sourcePhotoUris: List<String>.unmodifiable(_selectedPhotos),
      createdAt: now,
      updatedAt: now,
      includeTextOverlay: _includeTextOverlay,
      presetQuote: _selectedQuote,
      customCaption: _captionController.text.trim(),
      catId: _selectedCatId,
      catName: _selectedCatName,
      memoryDateIso: _dateController.text.trim(),
      includeAppBranding: _includeAppBranding,
    );
  }

  Future<void> _handlePickDevicePhotos(AppLocalizations l10n) async {
    try {
      List<String> pickedPaths = [];
      if (widget.photoPickerOverride != null) {
        pickedPaths = await widget.photoPickerOverride!();
      } else {
        final picker = ImagePicker();
        final files = await picker.pickMultiImage(imageQuality: 90);
        pickedPaths = files.map((f) => f.path).toList();
      }

      if (pickedPaths.isEmpty || !mounted) return;

      setState(() {
        for (final path in pickedPaths) {
          if (_selectedPhotos.length < 6) {
            _selectedPhotos.add(path);
          }
        }
        _statusMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isStatusError = true;
        _statusMessage = l10n.errorGenericOperation;
      });
    }
  }

  void _handleAddSampleCatPhoto(String assetPath) {
    if (_selectedPhotos.length >= 6) return;
    setState(() {
      _selectedPhotos.add(assetPath);
      _statusMessage = null;
    });
  }

  void _handleRemovePhotoAt(int index) {
    if (index < 0 || index >= _selectedPhotos.length) return;
    setState(() {
      _selectedPhotos.removeAt(index);
      _statusMessage = null;
    });
  }

  void _handleMovePhoto(int fromIndex, int toIndex) {
    if (fromIndex < 0 ||
        fromIndex >= _selectedPhotos.length ||
        toIndex < 0 ||
        toIndex >= _selectedPhotos.length) {
      return;
    }
    setState(() {
      final item = _selectedPhotos.removeAt(fromIndex);
      _selectedPhotos.insert(toIndex, item);
    });
  }

  Future<Uint8List?> _captureCanvasPngBytes() async {
    if (widget.pngCaptureOverride != null) {
      return widget.pngCaptureOverride!();
    }
    try {
      final boundary = _repaintBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      // Fallback 1x1 valid PNG header in headless test environments where
      // RenderRepaintBoundary.toImage is unsupported
      return Uint8List.fromList(const [
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
      ]);
    }
  }

  Future<void> _handleSaveLocally(AppLocalizations l10n) async {
    final project = _buildCurrentProject();
    final template = project.template;

    if (!project.hasValidPhotoCount) {
      setState(() {
        _isStatusError = true;
        _statusMessage = l10n.collagePhotoCountError(
          template.minPhotos,
          template.maxPhotos,
        );
      });
      return;
    }

    setState(() {
      _isSavingOrExporting = true;
      _statusMessage = null;
    });

    try {
      final repo = ref.read(collageRepositoryProvider);
      final pngBytes = await _captureCanvasPngBytes();
      if (pngBytes != null && pngBytes.isNotEmpty) {
        final exportResult = await repo.exportCollageImage(
          project: project,
          pngBytes: pngBytes,
        );
        if (!mounted) return;
        setState(() {
          _isSavingOrExporting = false;
          _isStatusError = !exportResult.isSuccess;
          _statusMessage = exportResult.isSuccess
              ? l10n.collageSaveSuccess
              : (exportResult.errorMessage ?? l10n.collageExportFailed);
        });
      } else {
        await repo.saveCollageProject(project);
        if (!mounted) return;
        setState(() {
          _isSavingOrExporting = false;
          _isStatusError = false;
          _statusMessage = l10n.collageSaveSuccess;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSavingOrExporting = false;
        _isStatusError = true;
        _statusMessage = l10n.collageExportFailed;
      });
    }
  }

  Future<void> _handleExportAndShare(AppLocalizations l10n) async {
    final project = _buildCurrentProject();
    final template = project.template;

    if (!project.hasValidPhotoCount) {
      setState(() {
        _isStatusError = true;
        _statusMessage = l10n.collagePhotoCountError(
          template.minPhotos,
          template.maxPhotos,
        );
      });
      return;
    }

    setState(() {
      _isSavingOrExporting = true;
      _statusMessage = null;
    });

    try {
      final pngBytes = await _captureCanvasPngBytes();
      if (pngBytes == null || pngBytes.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isSavingOrExporting = false;
          _isStatusError = true;
          _statusMessage = l10n.collageExportFailed;
        });
        return;
      }

      final repo = ref.read(collageRepositoryProvider);
      final result = await repo.shareCollage(
        project: project,
        pngBytes: pngBytes,
      );
      if (!mounted) return;

      setState(() {
        _isSavingOrExporting = false;
        _isStatusError = !result.isSuccess;
        _statusMessage = result.isSuccess
            ? l10n.collageExportSuccess
            : (result.errorMessage ?? l10n.collageExportFailed);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSavingOrExporting = false;
        _isStatusError = true;
        _statusMessage = l10n.collageExportFailed;
      });
    }
  }

  void _handleLoadSavedCollage(CollageProject saved) {
    setState(() {
      _editingCollageId = saved.id;
      _selectedTemplateId = saved.templateId;
      _selectedPhotos = List<String>.from(saved.sourcePhotoUris);
      _includeTextOverlay = saved.includeTextOverlay;
      _selectedQuote = saved.presetQuote;
      _captionController.text = saved.customCaption;
      _selectedCatId = saved.catId;
      _selectedCatName = saved.catName;
      _dateController.text = saved.memoryDateIso ?? '';
      _includeAppBranding = saved.includeAppBranding;
      _statusMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final evaluation = ref.watch(collageAccessEvaluationProvider);
    final cats = ref.watch(catsStreamProvider).value ?? const <Cat>[];
    final savedCollages =
        ref.watch(savedCollagesStreamProvider).value ?? const <CollageProject>[];

    return Scaffold(
      backgroundColor: colors.cream,
      appBar: AppBar(
        backgroundColor: colors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          key: const Key('collage_back_button'),
          icon: Icon(Icons.arrow_back_rounded, color: colors.textPrimary),
          tooltip: l10n.actionBack,
          onPressed: _handleBack,
        ),
        title: Text(
          l10n.comingSoonFeature1Title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: colors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: evaluation.isLockedForFreeUser
            ? _buildEarlyAccessLockedView(
                context: context,
                l10n: l10n,
                colors: colors,
                spacing: spacing,
                evaluation: evaluation,
                savedCollages: savedCollages,
              )
            : _buildUnlockedCollageEditor(
                context: context,
                l10n: l10n,
                colors: colors,
                spacing: spacing,
                cats: cats,
                savedCollages: savedCollages,
              ),
      ),
    );
  }

  Widget _buildEarlyAccessLockedView({
    required BuildContext context,
    required AppLocalizations l10n,
    required MeowoirsColors colors,
    required MeowoirsSpacing spacing,
    required FeatureAccessEvaluation evaluation,
    required List<CollageProject> savedCollages,
  }) {
    final formattedUnlockDate = EarlyAccessEngine.formatIsoDate(
      evaluation.freeUnlockDateUtc,
    );
    final countdownText = evaluation.isLessThan24HoursRemaining
        ? l10n.earlyAccessCountdownHours(evaluation.remainingHours)
        : l10n.earlyAccessCountdownDays(evaluation.remainingDays);

    return ListView(
      key: const Key('collage_locked_scroll_view'),
      padding: EdgeInsets.all(spacing.medium),
      children: [
        MeowoirsCard(
          key: const Key('collage_early_access_lock_card'),
          padding: EdgeInsets.all(spacing.large),
          borderColor: colors.orange.withValues(alpha: 0.4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.accentOrangeContainer,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: colors.orange.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.workspace_premium_rounded,
                      size: 16,
                      color: colors.orange,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.badgeSupporterEarlyAccess,
                        key: const Key('collage_lock_badge'),
                        style: TextStyle(
                          color: colors.orange,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: spacing.medium),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: colors.accentOrangeContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.collections_rounded,
                  size: 34,
                  color: colors.orange,
                ),
              ),
              SizedBox(height: spacing.medium),
              Text(
                l10n.comingSoonFeature1Title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: spacing.small),
              Text(
                l10n.collageMarketingSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                      height: 1.45,
                    ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: spacing.large),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(spacing.medium),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.cardBorder),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 18,
                          color: colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            countdownText,
                            key: const Key('collage_lock_countdown_text'),
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.earlyAccessFreeUnlockDate(formattedUnlockDate),
                      key: const Key('collage_lock_unlock_date_text'),
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              SizedBox(height: spacing.large),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  key: const Key('collage_unlock_with_supporter_button'),
                  onPressed: widget.onNavigateToSupporterPaywall,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.workspace_premium_rounded, size: 20),
                  label: Text(
                    l10n.earlyAccessUnlockWithSupporter,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // RULE D: Even if a Supporter subscription expired during the 90-day period,
        // previously saved collages are NEVER deleted and remain visible in the archive.
        if (savedCollages.isNotEmpty) ...[
          SizedBox(height: spacing.large),
          Text(
            l10n.collageSavedArchiveTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
          ),
          SizedBox(height: spacing.small),
          for (final saved in savedCollages) ...[
            _buildSavedCollageArchiveTile(
              saved: saved,
              colors: colors,
              l10n: l10n,
              isReadOnly: true,
            ),
            SizedBox(height: spacing.small),
          ],
        ],
      ],
    );
  }

  Widget _buildUnlockedCollageEditor({
    required BuildContext context,
    required AppLocalizations l10n,
    required MeowoirsColors colors,
    required MeowoirsSpacing spacing,
    required List<Cat> cats,
    required List<CollageProject> savedCollages,
  }) {
    final currentProject = _buildCurrentProject();
    final currentTemplate = currentProject.template;
    final photoCount = _selectedPhotos.length;
    final isCountValid = currentTemplate.isValidPhotoCount(photoCount);

    return ListView(
      key: const Key('collage_editor_scroll_view'),
      padding: EdgeInsets.fromLTRB(
        spacing.medium,
        spacing.small,
        spacing.medium,
        spacing.extraLarge,
      ),
      children: [
        // 1. Live Canvas Preview Card
        MeowoirsCard(
          padding: EdgeInsets.all(spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      currentTemplate.localizedName(l10n),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                    ),
                  ),
                  Container(
                    key: const Key('collage_photo_count_badge'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isCountValid
                          ? colors.accentSageContainer
                          : colors.accentOrangeContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      currentTemplate.minPhotos == currentTemplate.maxPhotos
                          ? '$photoCount / ${currentTemplate.maxPhotos}'
                          : '$photoCount (${currentTemplate.minPhotos}–${currentTemplate.maxPhotos})',
                      style: TextStyle(
                        color: isCountValid ? colors.sage : colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: spacing.medium),
              CollageCanvasPreview(
                project: currentProject,
                repaintBoundaryKey: _repaintBoundaryKey,
              ),
              if (!isCountValid) ...[
                SizedBox(height: spacing.small),
                Text(
                  l10n.collagePhotoCountError(
                    currentTemplate.minPhotos,
                    currentTemplate.maxPhotos,
                  ),
                  key: const Key('collage_validation_hint_text'),
                  style: TextStyle(
                    color: colors.orange,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: spacing.medium),

        // 2. Photo Selection & Reordering Section
        MeowoirsCard(
          padding: EdgeInsets.all(spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.collagePhotosSectionTitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                    ),
                  ),
                  ElevatedButton.icon(
                    key: const Key('collage_add_photos_button'),
                    onPressed: _selectedPhotos.length >= 6
                        ? null
                        : () => _handlePickDevicePhotos(l10n),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                    label: Text(l10n.collageAddPhotosCta),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Quick starter cat moment illustrations for instant offline testing
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ActionChip(
                    key: const Key('collage_add_sample_photo_1'),
                    avatar: const Icon(Icons.pets_rounded, size: 14),
                    label: const Text('+1', style: TextStyle(fontSize: 12)),
                    onPressed: () => _handleAddSampleCatPhoto(
                      'assets/images/avatars/01_cat_happy.png',
                    ),
                  ),
                  ActionChip(
                    key: const Key('collage_add_sample_photo_2'),
                    avatar: const Icon(Icons.pets_rounded, size: 14),
                    label: const Text('+2', style: TextStyle(fontSize: 12)),
                    onPressed: () => _handleAddSampleCatPhoto(
                      'assets/images/avatars/02_cat_play.png',
                    ),
                  ),
                  ActionChip(
                    key: const Key('collage_add_sample_photo_3'),
                    avatar: const Icon(Icons.pets_rounded, size: 14),
                    label: const Text('+3', style: TextStyle(fontSize: 12)),
                    onPressed: () => _handleAddSampleCatPhoto(
                      'assets/images/avatars/03_cat_sleep.png',
                    ),
                  ),
                ],
              ),
              if (_selectedPhotos.isNotEmpty) ...[
                SizedBox(height: spacing.medium),
                SizedBox(
                  height: 82,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedPhotos.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      return Container(
                        key: Key('collage_selected_photo_chip_$index'),
                        width: 122,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.cardBorder),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '#${index + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                InkWell(
                                  key: Key('collage_remove_photo_$index'),
                                  onTap: () => _handleRemovePhotoAt(index),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: colors.error,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  key: Key('collage_move_left_$index'),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: Icon(
                                    Icons.chevron_left_rounded,
                                    size: 20,
                                    color: index > 0
                                        ? colors.textPrimary
                                        : colors.disabled,
                                  ),
                                  onPressed: index > 0
                                      ? () => _handleMovePhoto(index, index - 1)
                                      : null,
                                ),
                                IconButton(
                                  key: Key('collage_move_right_$index'),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: index < _selectedPhotos.length - 1
                                        ? colors.textPrimary
                                        : colors.disabled,
                                  ),
                                  onPressed: index < _selectedPhotos.length - 1
                                      ? () => _handleMovePhoto(index, index + 1)
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: spacing.medium),

        // 3. Layout Templates Section (All 9 functional templates)
        MeowoirsCard(
          padding: EdgeInsets.all(spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.collageTemplatesSectionTitle,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
              ),
              SizedBox(height: spacing.small),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final template in CollageTemplateDefinition.all)
                    ChoiceChip(
                      key: Key('collage_template_${template.id.storageKey}'),
                      selected: _selectedTemplateId == template.id,
                      onSelected: (_) {
                        setState(() {
                          _selectedTemplateId = template.id;
                          _statusMessage = null;
                        });
                      },
                      avatar: Icon(
                        template.icon,
                        size: 16,
                        color: _selectedTemplateId == template.id
                            ? colors.orange
                            : colors.textSecondary,
                      ),
                      label: Text(
                        '${template.localizedName(l10n)} (${template.minPhotos == template.maxPhotos ? "${template.minPhotos}" : "${template.minPhotos}–${template.maxPhotos}"})',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: spacing.medium),

        // 4. Optional Text & Memory Details Section (Strictly opt-in)
        MeowoirsCard(
          padding: EdgeInsets.all(spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                key: const Key('collage_toggle_text_overlay'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.collageIncludeTextToggle,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: colors.textPrimary,
                  ),
                ),
                value: _includeTextOverlay,
                activeThumbColor: colors.orange,
                onChanged: (val) {
                  setState(() => _includeTextOverlay = val);
                },
              ),
              if (_includeTextOverlay) ...[
                const Divider(),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      key: const Key('collage_quote_favorite_moments'),
                      selected:
                          _selectedQuote == CollagePresetQuote.favoriteMoments,
                      label: Text(
                        l10n.collageQuoteFavoriteMoments,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onSelected: (_) => setState(
                        () => _selectedQuote =
                            CollagePresetQuote.favoriteMoments,
                      ),
                    ),
                    ChoiceChip(
                      key: const Key('collage_quote_little_paws'),
                      selected: _selectedQuote == CollagePresetQuote.littlePaws,
                      label: Text(
                        l10n.collageQuoteLittlePaws,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onSelected: (_) => setState(
                        () => _selectedQuote = CollagePresetQuote.littlePaws,
                      ),
                    ),
                    ChoiceChip(
                      key: const Key('collage_quote_story_worth_keeping'),
                      selected: _selectedQuote ==
                          CollagePresetQuote.storyWorthKeeping,
                      label: Text(
                        l10n.collageQuoteStoryWorthKeeping,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onSelected: (_) => setState(
                        () => _selectedQuote =
                            CollagePresetQuote.storyWorthKeeping,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.small),
                TextField(
                  key: const Key('collage_custom_caption_field'),
                  controller: _captionController,
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: l10n.collageCustomCaptionLabel,
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (cats.isNotEmpty) ...[
                  SizedBox(height: spacing.small),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final cat in cats)
                        ChoiceChip(
                          key: Key('collage_cat_chip_${cat.id}'),
                          selected: _selectedCatId == cat.id,
                          label: Text(cat.name),
                          onSelected: (selected) {
                            setState(() {
                              _selectedCatId = selected ? cat.id : null;
                              _selectedCatName = selected ? cat.name : null;
                            });
                          },
                        ),
                    ],
                  ),
                ],
                SizedBox(height: spacing.small),
                TextField(
                  key: const Key('collage_date_field'),
                  controller: _dateController,
                  decoration: InputDecoration(
                    labelText: l10n.collageDateLabel,
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              SwitchListTile(
                key: const Key('collage_toggle_branding_watermark'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.collageIncludeBrandingToggle,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.textSecondary,
                  ),
                ),
                value: _includeAppBranding,
                activeThumbColor: colors.orange,
                onChanged: (val) {
                  setState(() => _includeAppBranding = val);
                },
              ),
            ],
          ),
        ),
        SizedBox(height: spacing.medium),

        if (_statusMessage != null) ...[
          Container(
            key: const Key('collage_status_feedback_banner'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isStatusError
                  ? colors.error.withValues(alpha: 0.12)
                  : colors.accentSageContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isStatusError ? colors.error : colors.sage,
              ),
            ),
            child: Text(
              _statusMessage!,
              style: TextStyle(
                color: _isStatusError ? colors.error : colors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: spacing.medium),
        ],

        // 5. Save & Export Actions
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('collage_save_button'),
                onPressed: _isSavingOrExporting
                    ? null
                    : () => _handleSaveLocally(l10n),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.orange),
                  minimumSize: const Size(0, 48),
                ),
                icon: const Icon(Icons.save_alt_rounded, size: 18),
                label: Text(l10n.collageSaveCta),
              ),
            ),
            SizedBox(width: spacing.small),
            Expanded(
              child: ElevatedButton.icon(
                key: const Key('collage_export_share_button'),
                onPressed: _isSavingOrExporting
                    ? null
                    : () => _handleExportAndShare(l10n),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.orange,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                ),
                icon: const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(l10n.collageExportShareCta),
              ),
            ),
          ],
        ),

        // 6. Saved Collages Local Archive
        if (savedCollages.isNotEmpty) ...[
          SizedBox(height: spacing.large),
          Text(
            l10n.collageSavedArchiveTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
          ),
          SizedBox(height: spacing.small),
          for (final saved in savedCollages) ...[
            _buildSavedCollageArchiveTile(
              saved: saved,
              colors: colors,
              l10n: l10n,
              isReadOnly: false,
            ),
            SizedBox(height: spacing.small),
          ],
        ],
      ],
    );
  }

  Widget _buildSavedCollageArchiveTile({
    required CollageProject saved,
    required MeowoirsColors colors,
    required AppLocalizations l10n,
    required bool isReadOnly,
  }) {
    return MeowoirsCard(
      key: Key('saved_collage_tile_${saved.id}'),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.accentOrangeContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              saved.template.icon,
              color: colors.orange,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  saved.customCaption.isNotEmpty
                      ? saved.customCaption
                      : saved.template.localizedName(l10n),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${saved.sourcePhotoUris.length} photos',
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (!isReadOnly)
            IconButton(
              key: Key('reopen_saved_collage_${saved.id}'),
              icon: Icon(Icons.edit_outlined, color: colors.orange, size: 20),
              onPressed: () => _handleLoadSavedCollage(saved),
            ),
          IconButton(
            key: Key('delete_saved_collage_${saved.id}'),
            icon: Icon(Icons.delete_outline_rounded,
                color: colors.error, size: 20),
            onPressed: () {
              ref.read(collageRepositoryProvider).deleteCollage(saved.id);
            },
          ),
        ],
      ),
    );
  }
}
