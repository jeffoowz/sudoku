List<String> v2SchemaScript = [
  ''' ALTER TABLE submissions ADD COLUMN is_completed INTEGER NOT NULL DEFAULT 1 ''',
  ''' CREATE TABLE IF NOT EXISTS saved_games (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        difficulty TEXT NOT NULL,
        game_board TEXT NOT NULL,
        solver_board TEXT NOT NULL,
        user_input_map TEXT NOT NULL,
        initial_prefilled_map TEXT NOT NULL,
        notes_board TEXT NOT NULL,
        mistakes INTEGER NOT NULL,
        hints_remaining INTEGER NOT NULL,
        elapsed_seconds INTEGER NOT NULL,
        start_time INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
  ) ''',
  ''' CREATE TABLE IF NOT EXISTS user_preferences (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        enable_sound INTEGER NOT NULL DEFAULT 1,
        language TEXT NOT NULL DEFAULT 'en',
        enable_error_count INTEGER NOT NULL DEFAULT 1
  ) ''',
];
