import 'package:material_ui/material_ui.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text("Daily Challenges"));
  }
}
