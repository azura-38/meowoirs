import 'package:flutter/material.dart';

import '../../../collage/canvas/collage_canvas.dart';
import '../../../collage/controllers/collage_controller.dart';
import '../../../collage/presets/editorial_templates.dart';

/// Renders an [EditorialTemplate] as a real, non-interactive collage
/// composition using the production [CollageCanvas] in preview mode.
///
/// Every preview is a genuine [CollageController] state built from
/// [EditorialTemplate.buildSampleState] — the exact composition the user
/// gets when they tap "Edit This Design". Sample photos are bundled,
/// project-owned illustrations.
class ShowcaseTemplatePreview extends StatefulWidget {
  const ShowcaseTemplatePreview({super.key, required this.template});

  final EditorialTemplate template;

  @override
  State<ShowcaseTemplatePreview> createState() =>
      _ShowcaseTemplatePreviewState();
}

class _ShowcaseTemplatePreviewState extends State<ShowcaseTemplatePreview> {
  late final CollageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CollageController(
      initialState: widget.template.buildSampleState(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CollageCanvas(
        controller: _controller,
        isPreviewMode: true,
      ),
    );
  }
}
