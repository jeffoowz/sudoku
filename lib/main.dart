
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:sudoku/model/user_preference.dart';
import 'package:sudoku/repository/user_preference_repository.dart';
import 'package:sudoku/router.dart';
import 'package:sudoku/util/app_localizations.dart';

import 'constant/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UserPreferenceRepository().getPreferences();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserPreference>(
      valueListenable: userPreferenceNotifier,
      builder: (context, preference, child) {
        print("main ${preference.language}");
        Locale locale = preference.language == 'zh_Hant'
            ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
            : Locale(preference.language);

        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          theme: AppTheme.lightTheme,
          locale: locale,
          supportedLocales: const [
            Locale('en'),
            Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
          ],
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate
          ],
          builder: (context, child) {
            return ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: SafeArea(bottom: false, child: child!),
            );
          },
        );
      },
    );
  }
}
