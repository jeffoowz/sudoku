import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sudoku/screen/main_screen.dart';


void main() {
  runApp(const MainApp());
}

final GoRouter _router = GoRouter(routes: <RouteBase>[
  GoRoute(path: '/',
  builder:  (BuildContext context, GoRouterState state) {
    return HomeScreen();
  })
]);

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Hello World!'))),
    );
  }
}
