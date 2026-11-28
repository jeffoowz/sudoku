import 'package:material_ui/material_ui.dart';
import 'package:sudoku/screen/main_screen.dart';
import 'package:sudoku/screen/setting_screen.dart';
import 'package:sudoku/screen/statistic_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [MainScreen(), StatisticScreen(), SettingScreen()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          NavigationDestination(icon: Icon(Icons.home), label: 'Main'),
          NavigationDestination(icon: Icon(Icons.calendar_today), label: 'Statistic'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Setting'),
        ],
      ),
    );
  }
}
