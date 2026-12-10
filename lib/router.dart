import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/screen/game_screen.dart';
import 'package:sudoku/screen/main_screen.dart';
import 'package:sudoku/screen/setting_screen.dart';
import 'package:sudoku/screen/statistic_screen.dart';

final GoRouter router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const MainScreen();
      },
    ),
    GoRoute(
      path: '/game',
      builder: (BuildContext context, GoRouterState state) {
        final gameId = state.uri.queryParameters['gameId'];
        final String? difficulty = state.uri.queryParameters['difficulty'];
        final bool isContinue = state.uri.queryParameters['isContinue'] == 'true';
        Difficulty difficultyEnum = Difficulty.MEDIUM;
        if (difficulty != null) {
          difficultyEnum = Difficulty.values.firstWhere(
            (e) => e.toString() == 'Difficulty.$difficulty' || e.name == difficulty,
            orElse: () => Difficulty.MEDIUM,
          );
        }

        return GameScreen(gameId: gameId, difficulty: difficultyEnum, isContinue: isContinue);
      },
    ),
    GoRoute(
      path: "/statistic",
      builder: (BuildContext context, GoRouterState state) {
        return const StatisticScreen();
      },
    ),
    GoRoute(
      path: "/setting",
      builder: (BuildContext context, GoRouterState state) {
        return const SettingScreen();
      },
    ),
  ],
);
