import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/screen/game_screen.dart';
import 'package:sudoku/screen/home_screen.dart';
import 'package:sudoku/screen/profile/about_game_screen.dart';
import 'package:sudoku/screen/profile/setting_screen.dart';
import 'package:sudoku/screen/profile_screen.dart';

final GoRouter router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return HomeScreen();
      },
    ),
    GoRoute(
      path: '/profile',
      builder: (BuildContext context, GoRouterState state) {
        return ProfileScreen();
      },
    ),
    GoRoute(
      path: '/game',
      builder: (BuildContext context, GoRouterState state) {
        final gameId = state.uri.queryParameters['gameId'];
        final String? difficulty = state.uri.queryParameters['difficulty'];
        Difficulty difficultyEnum = Difficulty.MEDIUM;
        if (difficulty != null) {
          difficultyEnum = Difficulty.values.firstWhere((e) => e.toString() == 'Difficulty.$difficulty');
        }

        return GameScreen(gameId: gameId, difficulty: difficultyEnum);
      },
    ),
    GoRoute(
      path: "/profile",
      builder: (BuildContext context, GoRouterState state) {
        return ProfileScreen();
      },
    ),
    GoRoute(
      path: "/setting",
      builder: (BuildContext context, GoRouterState state) {
        return SettingScreen();
      },
    ),
    GoRoute(
      path: "/about-game",
      builder: (BuildContext context, GoRouterState state) {
        return AboutGameScreen();
      },
    ),
  ],
);
