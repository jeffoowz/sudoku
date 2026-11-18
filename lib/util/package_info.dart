import 'package:package_info_plus/package_info_plus.dart';

late final PackageInfo appPackageInfo;

Future<void> initPackageInfo() async {
  appPackageInfo = await PackageInfo.fromPlatform();
}
