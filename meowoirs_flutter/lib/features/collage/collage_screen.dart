import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../collage/controllers/collage_controller.dart';
import '../../collage/core/collage_types.dart';
import '../../collage/export/collage_exporter.dart' as adv_exporter;
import '../../collage/models/collage_layer.dart';
import '../../collage/models/collage_state.dart';
import '../../collage/theme/collage_theme.dart';
import '../../collage/widgets/collage_editor.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/meowoirs_theme.dart';
import '../../data/models/collage_project.dart';
import '../../data/models/collage_template.dart';
import '../../data/models/memory_photo_source.dart';
import '../../data/providers/collage_providers.dart';
import '../../data/providers/database_provider.dart';
import '../../domain/early_access/collage_template_access_policy.dart';
import '../../domain/early_access/early_access_providers.dart';
import '../../domain/early_access/feature_access_metadata.dart';
import '../../services/ads/ad_entitlement_state.dart';
import '../../services/collage/collage_branding_renderer.dart';
import '../../services/collage/collage_export_service.dart'
    show CollageExportConfig;
import '../../services/collage/collage_gallery_service.dart';
import '../../services/collage/collage_share_service.dart';
import '../../services/photo_picker/local_photo_storage.dart';
import '../../services/purchases/revenuecat_providers.dart';
import '../../widgets/meowoirs_card.dart';
import '../premium/premium_paywall_screen.dart';
import 'widgets/collage_canvas_preview.dart';
import 'widgets/collage_locked_preview.dart';

void _showCollageSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

void _showShareFeedback(
  BuildContext context,
  AppLocalizations l10n,
  CollageShareOutcome outcome,
) {
  if (!outcome.isSuccess && outcome.status != CollageShareStatus.dismissed) {
    _showCollageSnackBar(context, l10n.collageSharingFailed);
  }
}

void _showGalleryFeedback(
  BuildContext context,
  AppLocalizations l10n,
  CollageGallerySaveOutcome outcome,
) {
  final message = outcome.isSuccess
      ? l10n.collageGallerySaveSuccess
      : outcome.status == CollageGallerySaveStatus.permissionDenied
      ? l10n.collagePermissionDenied
      : l10n.collageGallerySaveFailed;
  _showCollageSnackBar(context, message);
}

class CollageScreen extends ConsumerStatefulWidget {
  const CollageScreen({
    super.key,
    this.imagePicker,
    this.collageId,
    this.initialEditorStateJson,
    this.useLegacyEditor = false,
  });

  final ImagePicker? imagePicker;
  final String? collageId;

  /// Serialized [CollageState] used to open the advanced editor with a
  /// prebuilt composition (e.g. a Collage Studio showcase design). Ignored
  /// when [collageId] is set or the legacy editor is requested. Saving the
  /// result creates a brand-new project — user projects are never touched.
  final String? initialEditorStateJson;
  final bool useLegacyEditor;

  @override
  ConsumerState<CollageScreen> createState() => _CollageScreenState();
}

class _CollageScreenState extends ConsumerState<CollageScreen> {
  late final ImagePicker _picker = widget.imagePicker ?? ImagePicker();
  final _canvasKey = GlobalKey();
  CollageTemplateId _template = CollageTemplateId.classicGrid;
  final List<String> _photos = [];
  final List<String?> _memoryIds = [];
  final Map<String, String> _memoryIdByUri = {};
  CollageProject? _savedProject;
  CollageController? _advancedController;
  bool _loadingInitialProject = false;
  bool _busy = false;
  bool _advancedPersistenceInFlight = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final initialId = widget.collageId?.trim();
    if (initialId != null && initialId.isNotEmpty) {
      _loadingInitialProject = true;
      _loadSavedProject(initialId);
    } else if (!widget.useLegacyEditor) {
      _advancedController = _buildControllerForShowcaseState();
    }
  }

  /// Builds the initial advanced-editor controller from an optional
  /// prebuilt showcase state, falling back to a fresh default project.
  ///
  /// SECURITY: the prebuilt state is re-validated against
  /// [CollageTemplateAccessPolicy] and the CURRENT RevenueCat entitlement,
  /// so a premium-locked design cannot be smuggled into the editor by
  /// pushing `/collage` with a serialized showcase state. Non-premium
  /// entitlement resolutions fail closed; the user simply gets a fresh
  /// default project instead of the locked design.
  CollageController _buildControllerForShowcaseState() {
    final rawJson = widget.initialEditorStateJson?.trim();
    if (rawJson != null && rawJson.isNotEmpty) {
      final loadResult = CollageState.tryDeserialize(rawJson);
      if (loadResult.state != null) {
        final entitlement = ref.read(premiumEntitlementStateProvider);
        if (CollageTemplateAccessPolicy.canOpenShowcaseState(
          state: loadResult.state!,
          entitlementState: entitlement,
        )) {
          return CollageController(initialState: loadResult.state);
        }
      }
    }
    return CollageController();
  }

  @override
  void dispose() {
    _advancedController?.dispose();
    super.dispose();
  }

  Future<void> _loadSavedProject(String collageId) async {
    try {
      final project = await ref
          .read(collageRepositoryProvider)
          .getCollageById(collageId);
      if (!mounted) return;
      if (project != null) {
        _savedProject = project;
        _template = project.templateId;
        _photos
          ..clear()
          ..addAll(project.sourcePhotoUris);
        _memoryIds
          ..clear()
          ..addAll(project.sourceMemoryIds);
        for (var i = 0; i < project.sourcePhotoUris.length; i++) {
          final memId = i < project.sourceMemoryIds.length
              ? project.sourceMemoryIds[i]
              : null;
          if (memId != null && memId.trim().isNotEmpty) {
            _memoryIdByUri[project.sourcePhotoUris[i]] = memId;
          }
        }
      }
      if (!widget.useLegacyEditor) {
        _advancedController?.dispose();
        _advancedController = _buildControllerForProject(project);
      }
    } catch (_) {
      if (!mounted) return;
      if (!widget.useLegacyEditor && _advancedController == null) {
        _advancedController = CollageController();
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showCollageSnackBar(
          context,
          AppLocalizations.of(context).errorGenericOperation,
        );
      });
    } finally {
      if (mounted) {
        setState(() => _loadingInitialProject = false);
      }
    }
  }

  CollageController _buildControllerForProject(CollageProject? project) {
    if (project != null) {
      final rawJson = project.editorStateJson?.trim();
      if (rawJson != null && rawJson.isNotEmpty) {
        final loadResult = CollageState.tryDeserialize(rawJson);
        if (loadResult.state != null) {
          if (loadResult.wasRecovered) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _showCollageSnackBar(
                context,
                AppLocalizations.of(context).errorGenericOperation,
              );
            });
          }
          return CollageController(initialState: loadResult.state);
        }
        if (loadResult.isCorrupt) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _showCollageSnackBar(
              context,
              AppLocalizations.of(context).errorGenericOperation,
            );
          });
        }
      }
      final layoutId = _mapLegacyTemplateToAdvancedLayout(project.templateId);
      final inputs = [
        for (var i = 0; i < project.sourcePhotoUris.length; i++)
          CollagePhotoInput(
            uri: project.sourcePhotoUris[i],
            label: 'Photo ${i + 1}',
          ),
      ];
      return CollageController(
        initialPhotos: inputs,
        initialLayoutId: layoutId,
      );
    }
    return CollageController();
  }

  String _mapLegacyTemplateToAdvancedLayout(CollageTemplateId id) =>
      switch (id) {
        CollageTemplateId.classicGrid => '4-grid-sym',
        CollageTemplateId.twoPhoto => '2-split-vertical',
        CollageTemplateId.threePhoto => '3-hero-left',
        CollageTemplateId.fourPhotoGrid => '4-grid-sym',
        CollageTemplateId.fivePhoto => '6-bento-editorial',
        CollageTemplateId.sixPhoto => '6-grid-2x3',
        CollageTemplateId.verticalStory => '9-grid-3x3',
        CollageTemplateId.polaroidInspired => 'freeform-scrapbook',
        CollageTemplateId.memoryBoard => '4-magazine-asym',
      };

  CollageTemplateId _mapAdvancedLayoutToTemplate(String layoutId) {
    if (layoutId.startsWith('2-')) return CollageTemplateId.twoPhoto;
    if (layoutId.startsWith('3-')) return CollageTemplateId.threePhoto;
    if (layoutId == '4-grid-sym') return CollageTemplateId.fourPhotoGrid;
    if (layoutId.startsWith('4-')) return CollageTemplateId.classicGrid;
    if (layoutId.startsWith('6-')) return CollageTemplateId.sixPhoto;
    if (layoutId.startsWith('9-')) return CollageTemplateId.verticalStory;
    if (layoutId == 'freeform-scrapbook') {
      return CollageTemplateId.polaroidInspired;
    }
    return CollageTemplateId.memoryBoard;
  }

  ({List<String> uris, List<String?> memoryIds}) _collectSourceMedia(
    CollageState state,
  ) {
    final uris = <String>[];
    final memIds = <String?>[];
    for (final layer in state.layers) {
      if (layer is PhotoLayer) {
        final uri = layer.imageUri?.trim();
        if (uri != null && uri.isNotEmpty) {
          uris.add(uri);
          memIds.add(_memoryIdByUri[uri]);
        }
      } else if (layer is BackgroundLayer) {
        final uri = layer.imagePath?.trim();
        if (uri != null && uri.isNotEmpty) {
          uris.add(uri);
          memIds.add(null);
        }
      }
    }
    return (uris: uris, memoryIds: memIds);
  }

  Future<List<CollagePhotoInput>> _pickAdvancedDevicePhotos({
    bool replaceSingle = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    try {
      final picked = await _picker.pickMultiImage(
        limit: replaceSingle ? 1 : 9,
        requestFullMetadata: false,
      );
      if (picked.isEmpty || !mounted) return const [];
      final paths = await ref
          .read(collageRepositoryProvider)
          .persistPickedPhotos(picked);
      if (!mounted) return const [];
      return [
        for (var i = 0; i < paths.length; i++)
          CollagePhotoInput(
            uri: paths[i],
            label: i < picked.length ? picked[i].name : 'Photo ${i + 1}',
          ),
      ];
    } on Exception {
      if (mounted) _message(l10n.collagePermissionDenied);
      return const [];
    }
  }

  Future<List<CollagePhotoInput>> _pickAdvancedMemoryPhotos({
    bool replaceSingle = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    final memories = await ref
        .read(collageRepositoryProvider)
        .getSelectableMemoryPhotos();
    if (!mounted) return const [];
    if (memories.isEmpty) {
      _message(l10n.collageNoMemoryPhotos);
      return const [];
    }
    final selected = await showModalBottomSheet<MemoryPhotoSource>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                l10n.collageSelectFromMemories,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final memory in memories)
              ListTile(
                leading: SizedBox(
                  width: 48,
                  height: 48,
                  child: switch (memory.resolvedFilePath) {
                    final String resolvedPath when resolvedPath.isNotEmpty =>
                      Image.file(
                        File(resolvedPath),
                        cacheWidth: 144,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.broken_image),
                      ),
                    _ => const Icon(Icons.broken_image),
                  },
                ),
                title: Text(memory.catName),
                subtitle: Text(memory.note),
                onTap: () => Navigator.pop(context, memory),
              ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return const [];
    _memoryIdByUri[selected.photoUri] = selected.memoryId;
    return [
      CollagePhotoInput(
        uri: selected.photoUri,
        label: selected.catName.isNotEmpty ? selected.catName : 'Memory',
      ),
    ];
  }

  Future<String?> _pickAdvancedBackgroundImage() async {
    final picked = await _pickAdvancedDevicePhotos(replaceSingle: true);
    if (picked.isEmpty) return null;
    return picked.first.uri;
  }

  Future<CollageProject?> _saveAdvancedState(
    CollageState state, {
    bool showFeedback = true,
  }) async {
    if (_advancedPersistenceInFlight) return null;
    _advancedPersistenceInFlight = true;
    try {
      return await _saveAdvancedStateCore(state, showFeedback: showFeedback);
    } finally {
      _advancedPersistenceInFlight = false;
    }
  }

  Future<CollageProject?> _saveAdvancedStateCore(
    CollageState state, {
    bool showFeedback = true,
  }) async {
    final l10n = AppLocalizations.of(context);
    final access = ref.read(collageAccessEvaluationProvider);
    if (!access.canCreateNew) {
      if (access.paywallRoutePath != null) {
        _navigateToPaywall(context, access.paywallRoutePath!);
      } else {
        _message(
          access.isEntitlementError
              ? l10n.collageEntitlementError
              : l10n.collageComingSoonDescription,
        );
      }
      return null;
    }

    final media = _collectSourceMedia(state);
    final mappedTemplate = _mapAdvancedLayoutToTemplate(state.layoutId);
    final serialized = state.serialize();
    final repo = ref.read(collageRepositoryProvider);
    final existing = _savedProject;

    final saved = existing == null
        ? await repo.createCollage(
            templateId: mappedTemplate,
            sourcePhotoUris: media.uris,
            sourceMemoryIds: media.memoryIds,
            editorStateJson: serialized,
            accessEvaluation: access,
          )
        : await repo.updateCollage(
            existing.copyWith(
              templateId: mappedTemplate,
              sourcePhotoUris: media.uris,
              sourceMemoryIds: media.memoryIds,
              editorStateJson: serialized,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
            ),
            accessEvaluation: access,
          );

    if (!mounted) return saved;
    setState(() {
      _savedProject = saved;
      _dirty = false;
    });
    if (showFeedback) {
      _message(l10n.collageSavedSuccess);
    }
    return saved;
  }

  Future<CollageExportResult?> _exportAdvancedBoundary(
    CollageState state,
    GlobalKey boundaryKey,
  ) async {
    if (_advancedPersistenceInFlight) return null;
    _advancedPersistenceInFlight = true;
    try {
      final l10n = AppLocalizations.of(context);
      final access = ref.read(collageAccessEvaluationProvider);
      if (!access.canCreateNew) {
        if (access.paywallRoutePath != null) {
          _navigateToPaywall(context, access.paywallRoutePath!);
        }
        return null;
      }

      final saved = await _saveAdvancedStateCore(state, showFeedback: false);
      if (saved == null || !mounted) return null;

      final premiumShowBranding = ref.read(
        collagePremiumBrandingPreferenceProvider,
      );
      final shouldBrand = CollageBrandingPolicy.shouldIncludeBranding(
        entitlementState: access.entitlementState,
        premiumShowBrandingPreference: premiumShowBranding,
      );

      final captured = await adv_exporter.CollageExporter.exportFromBoundary(
        boundaryKey: boundaryKey,
        state: state,
        resolutionScale: 2.0,
        maxDimensionPx: CollageExportConfig.defaultTargetMaxDimensionPx,
        saveToGallery: false,
        watermark: const adv_exporter.ExportWatermarkConfig(
          mode: adv_exporter.ExportWatermarkMode.none,
        ),
      );
      if (!mounted) return null;

      final exportOutcome = await ref
          .read(collageExportServiceProvider)
          .exportPngBytesForProject(
            project: saved.copyWith(includeAppBranding: shouldBrand),
            pngBytes: captured.bytes,
            accessEvaluation: access,
            includeBranding: shouldBrand,
            enforceValidPhotoCount: false,
          );

      if (!mounted) return null;
      if (!exportOutcome.isSuccess || exportOutcome.exportedFilePath == null) {
        _message(l10n.collageExportFailed);
        return null;
      }

      final finalBytes = exportOutcome.exportedBytes ?? captured.bytes;

      setState(() {
        _savedProject = exportOutcome.updatedProject;
        _dirty = false;
      });

      final galleryOutcome = await ref
          .read(collageGalleryServiceProvider)
          .saveToGallery(pngFilePath: exportOutcome.exportedFilePath!);

      if (mounted) {
        if (galleryOutcome.isSuccess) {
          _message(
            '${l10n.collageExportSuccess} · ${l10n.collageGallerySaveSuccess}',
          );
        } else if (galleryOutcome.status ==
            CollageGallerySaveStatus.permissionDenied) {
          _message(
            '${l10n.collageExportSuccess} (${l10n.collagePermissionDenied})',
          );
        } else {
          _message(l10n.collageExportSuccess);
        }
      }

      return CollageExportResult(
        bytes: finalBytes,
        width: exportOutcome.pixelWidth ?? captured.width,
        height: exportOutcome.pixelHeight ?? captured.height,
        mimeType: 'image/png',
        savedGalleryPath: galleryOutcome.isSuccess
            ? exportOutcome.exportedFilePath
            : null,
      );
    } catch (_) {
      if (mounted) {
        _message(AppLocalizations.of(context).collageExportFailed);
      }
      return null;
    } finally {
      _advancedPersistenceInFlight = false;
    }
  }

  CollageTemplateDefinition get _definition =>
      CollageTemplateDefinition.byId(_template);

  Future<void> _pickGallery({int? replaceIndex}) async {
    final l10n = AppLocalizations.of(context);
    try {
      final picked = await _picker.pickMultiImage(
        limit: _definition.maxPhotos,
        requestFullMetadata: false,
      );
      if (picked.isEmpty || !mounted) return;
      final repo = ref.read(collageRepositoryProvider);
      final paths = await repo.persistPickedPhotos(picked);
      if (!mounted) return;
      setState(() {
        _dirty = true;
        if (replaceIndex != null && replaceIndex < _photos.length) {
          _photos[replaceIndex] = paths.first;
          _memoryIds[replaceIndex] = null;
        } else {
          for (final path in paths) {
            if (_photos.length >= 6) break;
            _photos.add(path);
            _memoryIds.add(null);
          }
        }
      });
    } on Exception {
      if (mounted) _message(l10n.collagePermissionDenied);
    }
  }

  Future<void> _pickMemory({int? replaceIndex}) async {
    final l10n = AppLocalizations.of(context);
    final memories = await ref
        .read(collageRepositoryProvider)
        .getSelectableMemoryPhotos();
    if (!mounted) return;
    if (memories.isEmpty) {
      _message(l10n.collageNoMemoryPhotos);
      return;
    }
    final selected = await showModalBottomSheet<MemoryPhotoSource>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                l10n.collageSelectFromMemories,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final memory in memories)
              ListTile(
                leading: SizedBox(
                  width: 48,
                  height: 48,
                  child: switch (memory.resolvedFilePath) {
                    final String resolvedPath when resolvedPath.isNotEmpty =>
                      Image.file(
                        File(resolvedPath),
                        cacheWidth: 144,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.broken_image),
                      ),
                    _ => const Icon(Icons.broken_image),
                  },
                ),
                title: Text(memory.catName),
                subtitle: Text(memory.note),
                onTap: () => Navigator.pop(context, memory),
              ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _dirty = true;
      if (replaceIndex != null && replaceIndex < _photos.length) {
        _photos[replaceIndex] = selected.photoUri;
        _memoryIds[replaceIndex] = selected.memoryId;
      } else if (_photos.length < 6) {
        _photos.add(selected.photoUri);
        _memoryIds.add(selected.memoryId);
      }
    });
  }

  Future<void> _chooseSource({int? replaceIndex}) async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.collageFromDeviceGallery),
              onTap: () {
                Navigator.pop(context);
                _pickGallery(replaceIndex: replaceIndex);
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: Text(l10n.collageSelectFromMemories),
              onTap: () {
                Navigator.pop(context);
                _pickMemory(replaceIndex: replaceIndex);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _selectTemplate(CollageTemplateId id) {
    setState(() {
      _template = id;
      _dirty = true;
    });
    final overflow =
        _photos.length - CollageTemplateDefinition.byId(id).maxPhotos;
    if (overflow > 0) {
      _message(
        AppLocalizations.of(context).collageTemplateOverflowNotice(overflow),
      );
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final access = ref.read(collageAccessEvaluationProvider);
    if (!access.canCreateNew) {
      if (access.paywallRoutePath != null) {
        context.push(access.paywallRoutePath!);
      } else {
        _message(
          access.isEntitlementError
              ? l10n.collageEntitlementError
              : l10n.collageComingSoonDescription,
        );
      }
      return;
    }
    if (!_definition.isValidPhotoCount(_photos.length)) {
      _message(
        l10n.collagePhotoCountRequirement(
          _definition.minPhotos,
          _definition.maxPhotos,
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final repo = ref.read(collageRepositoryProvider);
      final existing = _savedProject;
      final project = existing == null
          ? await repo.createCollage(
              templateId: _template,
              sourcePhotoUris: _photos,
              sourceMemoryIds: _memoryIds,
              accessEvaluation: access,
            )
          : await repo.updateCollage(
              existing.copyWith(
                templateId: _template,
                sourcePhotoUris: _photos,
                sourceMemoryIds: _memoryIds,
                updatedAt: DateTime.now().millisecondsSinceEpoch,
                clearExportedFile: true,
              ),
              accessEvaluation: access,
            );
      if (!mounted) return;
      setState(() {
        _savedProject = project;
        _dirty = false;
      });
      _message(l10n.collageSavedSuccess);
    } catch (_) {
      if (mounted) _message(l10n.collageExportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() async {
    final project = _savedProject;
    if (project == null) return;
    setState(() => _busy = true);
    final access = ref.read(collageAccessEvaluationProvider);
    final premiumShowBranding = ref.read(
      collagePremiumBrandingPreferenceProvider,
    );
    final shouldBrand = CollageBrandingPolicy.shouldIncludeBranding(
      entitlementState: access.entitlementState,
      premiumShowBrandingPreference: premiumShowBranding,
    );
    final result = await ref
        .read(collageExportServiceProvider)
        .exportProjectFromBoundary(
          project: project.copyWith(includeAppBranding: shouldBrand),
          repaintBoundaryKey: _canvasKey,
          accessEvaluation: access,
          includeBranding: shouldBrand,
        );
    if (mounted) {
      if (result.isSuccess) {
        setState(() => _savedProject = result.updatedProject);
      }
      _message(
        result.isSuccess
            ? AppLocalizations.of(context).collageExportSuccess
            : AppLocalizations.of(context).collageExportFailed,
      );
      setState(() => _busy = false);
    }
  }

  Future<void> _setPremiumBranding(bool showBranding) async {
    try {
      await ref
          .read(preferencesRepositoryProvider)
          .setCollageBrandingEnabled(showBranding);
    } catch (_) {
      if (mounted) {
        _message(AppLocalizations.of(context).errorGenericOperation);
      }
    }
  }

  void _navigateToPaywall(BuildContext context, String paywallRoute) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push(paywallRoute);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (routeContext) => PremiumPaywallScreen(
            onBack: () => Navigator.of(routeContext).pop(),
          ),
        ),
      );
    }
  }

  void _message(String value) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));

  String _templateName(AppLocalizations l10n, CollageTemplateId id) =>
      switch (id) {
        CollageTemplateId.classicGrid => l10n.collageTemplateClassicGrid,
        CollageTemplateId.twoPhoto => l10n.collageTemplateTwoPhoto,
        CollageTemplateId.threePhoto => l10n.collageTemplateThreePhoto,
        CollageTemplateId.fourPhotoGrid => l10n.collageTemplateFourPhotoGrid,
        CollageTemplateId.fivePhoto => l10n.collageTemplateFivePhoto,
        CollageTemplateId.sixPhoto => l10n.collageTemplateSixPhoto,
        CollageTemplateId.verticalStory => l10n.collageTemplateVerticalStory,
        CollageTemplateId.polaroidInspired => l10n.collageTemplatePolaroid,
        CollageTemplateId.memoryBoard => l10n.collageTemplateMemoryBoard,
      };

  void _openArchive() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push('/collage/archive');
    } else {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const CollageArchiveScreen()));
    }
  }

  Future<bool> _confirmDiscardUnsaved() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.collageUnsavedChanges),
        content: Text(l10n.collageUnsavedChangesMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.collageKeepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.collageDiscardChanges),
          ),
        ],
      ),
    );
    return discard == true;
  }

  Widget _buildFreeUnlockedDarkroomBanner(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return Container(
      key: const Key('collage_free_unlocked_banner'),
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: CollageTheme.elevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CollageTheme.accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lock_open_rounded,
            color: CollageTheme.accent,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${l10n.collageAccessUnlockedTitle} · ${l10n.collageFreeAccessInfo}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: CollageTheme.ink, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;
    final access = ref.watch(collageAccessEvaluationProvider);
    final premiumShowBranding = ref.watch(
      collagePremiumBrandingPreferenceProvider,
    );

    if (!access.canCreateNew) {
      return Scaffold(
        backgroundColor: colors.cream,
        appBar: AppBar(
          backgroundColor: colors.cream,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(l10n.collageTitle),
          actions: [
            IconButton(
              tooltip: l10n.collageMyCollages,
              icon: const Icon(Icons.photo_library_outlined),
              onPressed: _openArchive,
            ),
          ],
        ),
        body: SafeArea(
          child: CollageLockedPreview(
            access: access,
            selectedTemplate: _template,
            onSelectTemplate: (id) => setState(() => _template = id),
            templateNameBuilder: _templateName,
            onTapUpgrade: access.paywallRoutePath == null
                ? null
                : () => _navigateToPaywall(context, access.paywallRoutePath!),
            onRetryEntitlement: access.isEntitlementError
                ? () => ref
                      .read(revenueCatControllerProvider.notifier)
                      .refreshCustomerInfo(forceRefresh: true)
                : null,
          ),
        ),
      );
    }

    if (!widget.useLegacyEditor) {
      if (_loadingInitialProject) {
        return Theme(
          data: CollageTheme.darkTheme(),
          child: const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        );
      }

      final showFreeUnlockedBanner =
          access.availabilityStatus ==
              FeatureAvailabilityStatus.availableToEveryone &&
          access.entitlementState != PremiumEntitlementState.premium;

      final exportedPath = _savedProject?.exportedFilePath;
      final extraActions = <Widget>[
        IconButton(
          key: const Key('collage_studio_entry_button'),
          tooltip: l10n.collageStudioTitle,
          icon: const Icon(Icons.auto_awesome_mosaic_outlined),
          onPressed: () => context.push('/collage/studio'),
        ),
        IconButton(
          tooltip: l10n.collageMyCollages,
          icon: const Icon(Icons.photo_library_outlined),
          onPressed: _openArchive,
        ),
        if (exportedPath != null)
          IconButton(
            tooltip: l10n.collageShare,
            icon: const Icon(Icons.share_outlined),
            onPressed: () async {
              final outcome = await ref
                  .read(collageShareServiceProvider)
                  .shareCollageFile(
                    pngFilePath: exportedPath,
                    isTemporaryFile: false,
                  );
              if (context.mounted) {
                _showShareFeedback(context, l10n, outcome);
              }
            },
          ),
        if (access.entitlementState == PremiumEntitlementState.premium)
          IconButton(
            key: const Key('collage_editor_branding_toggle'),
            tooltip: premiumShowBranding
                ? '${l10n.collageBrandingSettingTitle}: ${l10n.collageBrandingShow}'
                : '${l10n.collageBrandingSettingTitle}: ${l10n.collageBrandingHide}',
            icon: Icon(
              premiumShowBranding
                  ? Icons.branding_watermark
                  : Icons.branding_watermark_outlined,
              color: premiumShowBranding ? CollageTheme.accent : null,
            ),
            onPressed: () => _setPremiumBranding(!premiumShowBranding),
          ),
      ];

      return PopScope(
        canPop: !_dirty,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || !_dirty || !mounted) return;
          final discard = await _confirmDiscardUnsaved();
          if (discard && context.mounted) {
            setState(() => _dirty = false);
            Navigator.of(context).maybePop();
          }
        },
        child: CollageEditor(
          controller: _advancedController,
          title: l10n.collageTitle,
          headerBanner: showFreeUnlockedBanner
              ? _buildFreeUnlockedDarkroomBanner(context, l10n)
              : null,
          extraAppBarActions: extraActions,
          onPickPhotos: _pickAdvancedDevicePhotos,
          onPickFromMemories: _pickAdvancedMemoryPhotos,
          onPickBackgroundImage: _pickAdvancedBackgroundImage,
          onSaveProject: (state, _) async {
            await _saveAdvancedState(state);
          },
          onExportBoundary: _exportAdvancedBoundary,
          onDirtyChanged: (dirty) {
            if (mounted && _dirty != dirty) {
              setState(() => _dirty = dirty);
            }
          },
          onClose: () async {
            if (_dirty) {
              final discard = await _confirmDiscardUnsaved();
              if (!discard || !context.mounted) return;
              setState(() => _dirty = false);
            }
            if (context.mounted) {
              Navigator.of(context).maybePop();
            }
          },
        ),
      );
    }

    final project = CollageProject(
      id: _savedProject?.id ?? 'preview',
      templateId: _template,
      sourcePhotoUris: _photos.take(_definition.maxPhotos).toList(),
      createdAt: _savedProject?.createdAt ?? 0,
      updatedAt: _savedProject?.updatedAt ?? 0,
      includeAppBranding: false,
    );

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || !_dirty || !mounted) return;
        final discard = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.collageUnsavedChanges),
            content: Text(l10n.collageUnsavedChangesMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.collageKeepEditing),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.collageDiscardChanges),
              ),
            ],
          ),
        );
        if (discard == true && context.mounted) {
          setState(() => _dirty = false);
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: colors.cream,
        appBar: AppBar(
          backgroundColor: colors.cream,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(l10n.collageTitle),
          actions: [
            IconButton(
              tooltip: l10n.collageMyCollages,
              icon: const Icon(Icons.photo_library_outlined),
              onPressed: () {
                final router = GoRouter.maybeOf(context);
                if (router != null) {
                  router.push('/collage/archive');
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CollageArchiveScreen(),
                    ),
                  );
                }
              },
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (access.availabilityStatus ==
                      FeatureAvailabilityStatus.availableToEveryone &&
                  access.entitlementState != PremiumEntitlementState.premium)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: MeowoirsCard(
                    key: const Key('collage_free_unlocked_banner'),
                    backgroundColor: colors.accentSageContainer,
                    borderColor: colors.sage,
                    shape: shapes.mediumShape,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock_open_rounded,
                          color: colors.sage,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.collageAccessUnlockedTitle,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.collageFreeAccessInfo,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    l10n.collageChooseTemplate,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    l10n.collagePhotoCountStatus(
                      _photos.length,
                      _definition.maxPhotos,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 122,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final template in CollageTemplateDefinition.all)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Semantics(
                            selected: _template == template.id,
                            child: InkWell(
                              key: Key(
                                'collage_template_${template.id.storageKey}',
                              ),
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _selectTemplate(template.id),
                              child: Container(
                                width: 110,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _template == template.id
                                      ? Theme.of(context)
                                            .colorScheme
                                            .primaryContainer
                                      : Theme.of(context).colorScheme.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _template == template.id
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context)
                                              .colorScheme
                                              .outlineVariant,
                                    width: _template == template.id ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: _TemplateMiniature(
                                        definition: template,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _templateName(l10n, template.id),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.collageSelectedPhotos,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _chooseSource(),
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(l10n.collageChoosePhotos),
                  ),
                ],
              ),
              if (_photos.length > _definition.maxPhotos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.collageTemplateOverflowNotice(
                          _photos.length - _definition.maxPhotos,
                        ),
                      ),
                      Text(
                        _photos
                            .skip(_definition.maxPhotos)
                            .toList()
                            .asMap()
                            .keys
                            .map(
                              (index) =>
                                  '${l10n.collageSelectedPhotos} ${_definition.maxPhotos + index + 1}',
                            )
                            .join(', '),
                        key: const Key('collage_unplaced_photo_indices'),
                      ),
                    ],
                  ),
                ),
              for (var i = 0; i < _photos.length; i++)
                Builder(
                  builder: (context) {
                    final resolvedPhoto =
                        LocalPhotoStorage.resolveExistingFileSync(_photos[i]);
                    return ListTile(
                      key: Key('collage_photo_$i'),
                      leading: resolvedPhoto != null
                          ? CircleAvatar(
                              backgroundImage: FileImage(resolvedPhoto),
                              child: Text('${i + 1}'),
                            )
                          : CircleAvatar(
                              key: Key('collage_photo_missing_$i'),
                              child: const Icon(
                                Icons.broken_image_outlined,
                                size: 18,
                              ),
                            ),
                      title: Text('${l10n.collageSelectedPhotos} ${i + 1}'),
                      trailing: Wrap(
                        children: [
                          IconButton(
                            tooltip: l10n.collageMoveLeft,
                            onPressed: i == 0
                                ? null
                                : () => setState(() {
                                    _dirty = true;
                                    final v = _photos.removeAt(i);
                                    _photos.insert(i - 1, v);
                                    final memoryId = _memoryIds.removeAt(i);
                                    _memoryIds.insert(i - 1, memoryId);
                                  }),
                            icon: const Icon(Icons.arrow_upward),
                          ),
                          IconButton(
                            tooltip: l10n.collageMoveRight,
                            onPressed: i == _photos.length - 1
                                ? null
                                : () => setState(() {
                                    _dirty = true;
                                    final v = _photos.removeAt(i);
                                    _photos.insert(i + 1, v);
                                    final memoryId = _memoryIds.removeAt(i);
                                    _memoryIds.insert(i + 1, memoryId);
                                  }),
                            icon: const Icon(Icons.arrow_downward),
                          ),
                          IconButton(
                            tooltip: l10n.collageReplacePhoto,
                            onPressed: () => _chooseSource(replaceIndex: i),
                            icon: const Icon(Icons.swap_horiz),
                          ),
                          IconButton(
                            tooltip: l10n.collageRemovePhoto,
                            onPressed: () => setState(() {
                              _dirty = true;
                              _photos.removeAt(i);
                              _memoryIds.removeAt(i);
                            }),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              const SizedBox(height: 18),
              Text(
                l10n.collagePreview,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              CollageCanvasPreview(
                project: project,
                repaintBoundaryKey: _canvasKey,
                onTapSlot: (i) => _chooseSource(replaceIndex: i),
              ),
              const SizedBox(height: 18),
              if (access.entitlementState ==
                  PremiumEntitlementState.premium) ...[
                MeowoirsCard(
                  key: const Key('collage_editor_branding_card'),
                  shape: shapes.mediumShape,
                  padding: EdgeInsets.zero,
                  child: SwitchListTile.adaptive(
                    key: const Key('collage_editor_branding_switch'),
                    value: premiumShowBranding,
                    activeTrackColor: colors.orange,
                    title: Text(
                      l10n.collageBrandingSettingTitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      premiumShowBranding
                          ? l10n.collageBrandingShow
                          : l10n.collageBrandingHide,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.textSecondary),
                    ),
                    onChanged: _setPremiumBranding,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton.icon(
                onPressed: _busy ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(l10n.collageSave),
              ),
              if (_savedProject != null) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _export,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(l10n.collageExportPng),
                ),
                OutlinedButton.icon(
                  onPressed: _savedProject?.exportedFilePath == null
                      ? null
                      : () async {
                          final outcome = await ref
                              .read(collageShareServiceProvider)
                              .shareCollageFile(
                                pngFilePath: _savedProject!.exportedFilePath!,
                                isTemporaryFile: false,
                              );
                          if (context.mounted) {
                            _showShareFeedback(context, l10n, outcome);
                          }
                        },
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l10n.collageShare),
                ),
                OutlinedButton.icon(
                  onPressed: _savedProject?.exportedFilePath == null
                      ? null
                      : () async {
                          final outcome = await ref
                              .read(collageGalleryServiceProvider)
                              .saveToGallery(
                                pngFilePath: _savedProject!.exportedFilePath!,
                              );
                          if (context.mounted) {
                            _showGalleryFeedback(context, l10n, outcome);
                          }
                        },
                  icon: const Icon(Icons.download_outlined),
                  label: Text(l10n.collageSaveToGallery),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateMiniature extends StatelessWidget {
  const _TemplateMiniature({required this.definition});
  final CollageTemplateDefinition definition;
  @override
  Widget build(BuildContext context) {
    final slots = definition.computeSlots(definition.minPhotos);
    return AspectRatio(
      aspectRatio: 1.2,
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          children: [
            for (final slot in slots)
              Positioned(
                left: slot.left * c.maxWidth,
                top: slot.top * c.maxHeight,
                width: slot.width * c.maxWidth,
                height: slot.height * c.maxHeight,
                child: Padding(
                  padding: const EdgeInsets.all(1.5),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CollageArchiveScreen extends ConsumerWidget {
  const CollageArchiveScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final projects = ref.watch(savedCollagesStreamProvider);
    final access = ref.watch(collageAccessEvaluationProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.collageMyCollages)),
      body: projects.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.memoriesErrorDesc)),
        data: (items) => items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.photo_library_outlined, size: 52),
                      const SizedBox(height: 12),
                      Text(
                        l10n.collageEmptyArchive,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(l10n.collageEmptyArchiveSubtitle),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  if (access.isSavedArchiveReadOnly)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Card(
                        key: const Key('collage_archive_readonly_notice'),
                        child: ListTile(
                          leading: const Icon(Icons.lock_outline),
                          title: Text(l10n.collageReadOnlyArchiveNotice),
                        ),
                      ),
                    ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: .78,
                          ),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final item = items[i];
                        final path = item.exportedFilePath;
                        final file = path == null ? null : File(path);
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              Expanded(
                                child: file != null && file.existsSync()
                                    ? Image.file(
                                        file,
                                        cacheWidth: 360,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.broken_image_outlined,
                                          size: 48,
                                        ),
                                      )
                                    : const Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          size: 48,
                                        ),
                                      ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(
                                  MaterialLocalizations.of(context)
                                      .formatShortDate(
                                        DateTime.fromMillisecondsSinceEpoch(
                                          item.createdAt,
                                        ),
                                      ),
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: l10n.collageOpen,
                                      visualDensity: VisualDensity.compact,
                                      iconSize: 20,
                                      icon: const Icon(Icons.open_in_new),
                                      onPressed: () => context.push(
                                        '/collage/archive/${item.id}',
                                      ),
                                    ),
                                    if (!access.isSavedArchiveReadOnly)
                                      IconButton(
                                        tooltip: l10n.collageEdit,
                                        visualDensity: VisualDensity.compact,
                                        iconSize: 20,
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () {
                                          final router = GoRouter.maybeOf(
                                            context,
                                          );
                                          if (router != null) {
                                            router.push(
                                              '/collage?collageId=${item.id}',
                                            );
                                          } else {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => CollageScreen(
                                                  collageId: item.id,
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    IconButton(
                                      tooltip: l10n.collageShare,
                                      visualDensity: VisualDensity.compact,
                                      iconSize: 20,
                                      icon: const Icon(Icons.share_outlined),
                                      onPressed:
                                          file == null || !file.existsSync()
                                          ? null
                                          : () async {
                                              final outcome = await ref
                                                  .read(
                                                    collageShareServiceProvider,
                                                  )
                                                  .shareCollageFile(
                                                    pngFilePath: file.path,
                                                    isTemporaryFile: false,
                                                  );
                                              if (context.mounted) {
                                                _showShareFeedback(
                                                  context,
                                                  l10n,
                                                  outcome,
                                                );
                                              }
                                            },
                                    ),
                                    IconButton(
                                      tooltip: l10n.collageSaveToGallery,
                                      visualDensity: VisualDensity.compact,
                                      iconSize: 20,
                                      icon: const Icon(Icons.download_outlined),
                                      onPressed:
                                          file == null || !file.existsSync()
                                          ? null
                                          : () async {
                                              final outcome = await ref
                                                  .read(
                                                    collageGalleryServiceProvider,
                                                  )
                                                  .saveToGallery(
                                                    pngFilePath: file.path,
                                                  );
                                              if (context.mounted) {
                                                _showGalleryFeedback(
                                                  context,
                                                  l10n,
                                                  outcome,
                                                );
                                              }
                                            },
                                    ),
                                    if (!access.isSavedArchiveReadOnly)
                                      IconButton(
                                        tooltip: l10n.collageDelete,
                                        visualDensity: VisualDensity.compact,
                                        iconSize: 20,
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () async {
                                          final yes = await showDialog<bool>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: Text(
                                                l10n.collageDeleteConfirmTitle,
                                              ),
                                              content: Text(
                                                l10n.collageDeleteConfirmMessage,
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        false,
                                                      ),
                                                  child: Text(
                                                    l10n.collageCancel,
                                                  ),
                                                ),
                                                FilledButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        true,
                                                      ),
                                                  child: Text(
                                                    l10n.collageDelete,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (yes == true) {
                                            await ref
                                                .read(collageRepositoryProvider)
                                                .deleteCollage(item.id);
                                          }
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class CollageDetailScreen extends ConsumerWidget {
  const CollageDetailScreen({super.key, required this.collageId});
  final String collageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.collagePreview)),
      body: FutureBuilder<CollageProject?>(
        future: ref.read(collageRepositoryProvider).getCollageById(collageId),
        builder: (context, snapshot) {
          final project = snapshot.data;
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (project == null) {
            return Center(child: Text(l10n.memoryNotFoundTitle));
          }
          final file = project.exportedFilePath == null
              ? null
              : File(project.exportedFilePath!);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (file != null && file.existsSync())
                Image.file(
                  file,
                  cacheWidth: 1440,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) =>
                      CollageCanvasPreview(project: project),
                )
              else
                CollageCanvasPreview(project: project),
              const SizedBox(height: 16),
              Text(
                MaterialLocalizations.of(context).formatShortDate(
                  DateTime.fromMillisecondsSinceEpoch(project.createdAt),
                ),
              ),
              const SizedBox(height: 12),
              if (!ref
                  .watch(collageAccessEvaluationProvider)
                  .isSavedArchiveReadOnly)
                OutlinedButton.icon(
                  onPressed: () {
                    final router = GoRouter.maybeOf(context);
                    if (router != null) {
                      router.push('/collage?collageId=${project.id}');
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CollageScreen(collageId: project.id),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.collageEdit),
                ),
              OutlinedButton.icon(
                onPressed: file == null || !file.existsSync()
                    ? null
                    : () async {
                        final outcome = await ref
                            .read(collageShareServiceProvider)
                            .shareCollageFile(
                              pngFilePath: file.path,
                              isTemporaryFile: false,
                            );
                        if (context.mounted) {
                          _showShareFeedback(context, l10n, outcome);
                        }
                      },
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.collageShare),
              ),
              OutlinedButton.icon(
                onPressed: file == null || !file.existsSync()
                    ? null
                    : () async {
                        final outcome = await ref
                            .read(collageGalleryServiceProvider)
                            .saveToGallery(pngFilePath: file.path);
                        if (context.mounted) {
                          _showGalleryFeedback(context, l10n, outcome);
                        }
                      },
                icon: const Icon(Icons.download_outlined),
                label: Text(l10n.collageSaveToGallery),
              ),
            ],
          );
        },
      ),
    );
  }
}
