import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sudoku/router.dart';
import 'package:sudoku/util/package_info.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initPackageInfo();

  if (!kIsWeb) {
    MobileAds.instance.initialize();
  }
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      builder: (context, child) {
        return ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: SafeArea(bottom: false, child: child!),
        );
      },
    );
  }
}
