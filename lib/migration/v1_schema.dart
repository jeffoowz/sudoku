List<String> v1SchemaScript = [
  ''' CREATE TABLE submissions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        difficulty TEXT NOT NULL,
        mistake_count INTEGER NOT NULL,
        max_mistake_allowed INTEGER NOT NULL,
        start_time INTEGER NOT NULL,
        finished_time INTEGER NOT NULL,
        duration_seconds INTEGER NOT NULL,
        is_won INTEGER NOT NULL
  )''',
];
