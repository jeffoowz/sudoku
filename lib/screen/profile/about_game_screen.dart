import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sudoku/util/package_info.dart';

class AboutGameScreen extends StatelessWidget {
  const AboutGameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: getPackageInfo(),
      builder: (context, asyncSnapshot) {
        if (asyncSnapshot.hasError || !asyncSnapshot.hasData) {
          return Padding(padding: const EdgeInsets.all(16.0), child: Text('Error loading app info: ${asyncSnapshot.error}'));
        }

        return Scaffold(
          appBar: AppBar(
            title: Text("About Game"),
            centerTitle: true,
            leading: IconButton(
              tooltip: 'Back to Main Screen',
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                context.go('/');
              },
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                margin: EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 3, child: Icon(Icons.apps_rounded, size: 48.0, color: Theme.of(context).primaryColor)),
                    Expanded(
                      flex: 7,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(asyncSnapshot.data!.appName, style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4.0),
                          Text('Version ${asyncSnapshot.data!.version}', style: TextStyle(fontSize: 14.0, color: Colors.grey[700])),
                          const SizedBox(height: 4.0),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                clipBehavior: Clip.antiAlias, // Keeps button ripples inside the rounded card corners
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("More Games", style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500)),
                            Icon(Icons.chevron_right, size: 22.0),
                          ],
                        ),
                      ),
                      const Divider(height: 1, thickness: 1),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Visit Our Site", style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500)),
                            Icon(Icons.chevron_right, size: 22.0),
                          ],
                        ),
                      ),
                      const Divider(height: 1, thickness: 1),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Checkout Our Instagram", style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500)),
                            Icon(Icons.chevron_right, size: 22.0),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
