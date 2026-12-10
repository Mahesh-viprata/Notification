import 'package:finroute_collect/core/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

extension L10nBuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get isTelugu => Localizations.localeOf(this).languageCode == 'te';
}
