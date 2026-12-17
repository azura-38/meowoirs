import 'package:flutter/widgets.dart';

import '../../core/localization/app_localizations.dart';

/// Nullable localization lookup for the collage module.
///
/// Returns the app's [AppLocalizations] when localization delegates are
/// available (always the case inside the MEOWOIRS app), or `null` when the
/// module is pumped without delegates (e.g. module-level widget tests or the
/// standalone module harness). Callers fall back to English labels:
///
/// ```dart
/// Text(collageL10n(context)?.collageUiUndo ?? 'Undo')
/// ```
AppLocalizations? collageL10n(BuildContext context) =>
    Localizations.of<AppLocalizations>(context, AppLocalizations);
