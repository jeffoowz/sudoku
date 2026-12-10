import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  Map<String, String> _localizedStrings = {};

  Future<bool> load() async {
    String langCode = 'en';
    if (locale.languageCode.toLowerCase() == 'zh' && locale.scriptCode?.toLowerCase() == 'hant') {
      langCode = 'zh_Hant';
    }

    String jsonString;
    try {
      jsonString = await rootBundle.loadString('asset/language/$langCode.json');
    } catch (e) {
      debugPrint('Failed to load $langCode.json: $e');
      jsonString = await rootBundle.loadString('asset/language/en.json');
    }

    try {
      Map<String, dynamic> jsonMap = jsonDecode(jsonString);
      _localizedStrings = jsonMap.map((key, value) {
        return MapEntry(key, value.toString());
      });
    } catch (e) {
      debugPrint('JSON syntax error in $langCode.json: $e');
    }

    return true;
  }

  String translate(String key, [Map<String, dynamic>? args]) {
    String translation = _localizedStrings[key] ?? key;

    if (args != null) {
      args.forEach((placeholder, value) {
        translation = translation.replaceAll('{$placeholder}', value.toString());
      });
    }

    return translation;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'zh'].contains(locale.languageCode.toLowerCase());
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension TranslateExtension on BuildContext {
  String tr(String key, [Map<String, dynamic>? args]) {
    return AppLocalizations.of(this)?.translate(key, args) ?? key;
  }
}
