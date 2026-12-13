import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/localization/app_localizations.dart';
import '../../data/models/collage_project.dart';
import '../../data/models/collage_template.dart';
import '../../data/models/memory_photo_source.dart';
import '../../data/providers/collage_providers.dart';
import '../../domain/early_access/early_access_providers.dart';
import '../../domain/early_access/feature_access_metadata.dart';
import '../../services/collage/collage_gallery_service.dart';
import '../../services/collage/collage_share_service.dart';
import '../../services/photo_picker/local_photo_storage.dart';
import '../../services/purchases/revenuecat_providers.dart';
import 'widgets/collage_canvas_preview.dart';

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
  const CollageScreen({super.key, this.imagePicker});

  final ImagePicker? imagePicker;

  @override
  ConsumerState<CollageScreen> createState() => _CollageScreenState();
}

class _CollageScreenState extends ConsumerState<CollageScreen> {
  late final ImagePicker _picker = widget.imagePicker ?? ImagePicker();
  final _canvasKey = GlobalKey();
  CollageTemplateId _template = CollageTemplateId.classicGrid;
  final List<String> _photos = [];
  final List<String?> _memoryIds = [];
  CollageProject? _savedProject;
  bool _busy = false;
  bool _dirty = false;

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
    final result = await ref
        .read(collageExportServiceProvider)
        .exportProjectFromBoundary(
          project: project,
          repaintBoundaryKey: _canvasKey,
          accessEvaluation: ref.read(collageAccessEvaluationProvider),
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

  void _message(String value) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(value)));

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final access = ref.watch(collageAccessEvaluationProvider);
    final project = CollageProject(
      id: _savedProject?.id ?? 'preview',
      templateId: _template,
      sourcePhotoUris: _photos.take(_definition.maxPhotos).toList(),
      createdAt: _savedProject?.createdAt ?? 0,
      updatedAt: _savedProject?.updatedAt ?? 0,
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
        appBar: AppBar(
          title: Text(l10n.collageTitle),
          actions: [
            IconButton(
              tooltip: l10n.collageMyCollages,
              icon: const Icon(Icons.photo_library_outlined),
              onPressed: () => context.push('/collage/archive'),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (access.availabilityStatus ==
                  FeatureAvailabilityStatus.comingSoon)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.lock_clock_outlined),
                    title: Text(l10n.collageComingSoon),
                    subtitle: Text(l10n.collageComingSoonDescription),
                  ),
                ),
              if (access.availabilityStatus ==
                  FeatureAvailabilityStatus.premiumEarlyAccessLocked)
                Card(
                  key: const Key('collage_early_access_lock_card'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.workspace_premium_outlined),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.collagePremiumEarlyAccess,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(l10n.collageEarlyAccessDescription),
                        if (access.showCountdown) ...[
                          const SizedBox(height: 6),
                          Text(
                            access.isLessThan24HoursRemaining
                                ? l10n.collageFreeUnlockInHours(
                                    access.remainingHours,
                                  )
                                : l10n.collageFreeUnlockInDays(
                                    access.remainingDays,
                                  ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                        const SizedBox(height: 12),
                        FilledButton(
                          key: const Key('collage_unlock_premium_button'),
                          onPressed: access.paywallRoutePath == null
                              ? null
                              : () => context.push(access.paywallRoutePath!),
                          child: Text(l10n.collageUnlockWithPremium),
                        ),
                      ],
                    ),
                  ),
                ),
              if (access.isEntitlementLoading)
                Card(
                  child: ListTile(title: Text(l10n.collageEntitlementLoading)),
                ),
              if (access.isEntitlementError)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(l10n.collageEntitlementError),
                    trailing: TextButton(
                      key: const Key('collage_entitlement_retry_button'),
                      onPressed: () => ref
                          .read(revenueCatControllerProvider.notifier)
                          .refreshCustomerInfo(forceRefresh: true),
                      child: Text(l10n.collageRetry),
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
                                      ? Theme.of(
                                          context,
                                        ).colorScheme.primaryContainer
                                      : Theme.of(context).colorScheme.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _template == template.id
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(
                                            context,
                                          ).colorScheme.outlineVariant,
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
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall,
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
                                  MaterialLocalizations.of(
                                    context,
                                  ).formatShortDate(
                                    DateTime.fromMillisecondsSinceEpoch(
                                      item.createdAt,
                                    ),
                                  ),
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ),
                              Wrap(
                                alignment: WrapAlignment.center,
                                children: [
                                  IconButton(
                                    tooltip: l10n.collageOpen,
                                    icon: const Icon(Icons.open_in_new),
                                    onPressed: () => context.push(
                                      '/collage/archive/${item.id}',
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l10n.collageShare,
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
                                                onPressed: () => Navigator.pop(
                                                  context,
                                                  false,
                                                ),
                                                child: Text(l10n.collageCancel),
                                              ),
                                              FilledButton(
                                                onPressed: () => Navigator.pop(
                                                  context,
                                                  true,
                                                ),
                                                child: Text(l10n.collageDelete),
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
