import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:material_ui/material_ui.dart' hide GlobalMaterialLocalizations;
import 'package:sudoku/model/user_preference.dart';
import 'package:sudoku/repository/user_preference_repository.dart';
import 'package:sudoku/router.dart';
import 'package:sudoku/util/app_localizations.dart';
import 'package:sudoku/util/package_info.dart';

import 'constant/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initPackageInfo();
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
        Locale locale = const Locale('en');

        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          theme: AppTheme.lightTheme,
          locale: locale,
          supportedLocales: const [
            Locale('en'),
            Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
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
