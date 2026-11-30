# Sudoku - Flutter Mobile App

A clean, modern Sudoku game built with **Flutter** and **Dart**. Features smart cell highlighting,
note-taking, mistake tracking, game state persistence, and comprehensive player statistics.

---

## Screenshots

|                              Game Statistics                              |                            Home Menu                             |                               Gameplay                               |
|:-------------------------------------------------------------------------:|:----------------------------------------------------------------:|:--------------------------------------------------------------------:|
| <img src="docs/statistic_screen.png" width="250" alt="Game Statistics Screen" /> | <img src="docs/main_screen.png" width="250" alt="Home Screen" /> | <img src="docs/game_screen.png" width="250" alt="Gameplay Screen" /> |

---

## Features

* **Clean Home Interface (`docs/main_screen.pn`):** Quick access to resume an active game (**Continue**), view
  performance (**Statistic**), or customize preferences (**Setting**).
* **Interactive Sudoku Board (`docs/game_screen.png`):**
    * **Smart Highlighting:** Automatically highlights the selected cell's row, column, 3x3 subgrid,
      and matching numbers across the board.
    * **Gameplay Tools:** Includes **Undo**, **Erase**, toggleable **Notes** mode (`ON`/`OFF`), and
      a **Hints** counter.
    * **Session Controls:** Track progress (`3 / 40`), restart the current puzzle, or pause the game
      anytime.
* **Detailed Game Statistics (`docs/statistic_screen.png`):**
    * **Difficulty Filtering:** Filter metrics across **All**, **Easy**, **Medium**, **Hard**, and *
      *Expert** modes.
    * **Performance Metrics:** Tracks **Win Rate**, **Games Started**, **Games Won**, **Uncompleted
      ** games, **Flawless Wins**, **Best Time**, and **Average Time**.
    * **Recent Submissions:** View a history log of completed games with timestamps, mistake counts,
      completion times, and flawless badges, plus an option to reset stats.

---

## Getting Started

### Prerequisites

* [Flutter SDK](https://flutter.dev) (3.0 or higher recommended)
* Dart SDK
* Android Studio / VS Code with an Android/iOS emulator or physical device

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/jeffoowz/sudoku.git
   cd sudoku
   ```

2. **Add your screenshots:**
   Place `p1.png`, `docs/main_screen.pn`, and `p3.png` in the root directory of your repository (or update the
   `src` paths in the table above if you move them to an `assets/` folder).

3. **Install dependencies:**
   ```bash
   flutter pub get
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

---

## Tech Stack

* **Framework:** Flutter
* **Language:** Dart
