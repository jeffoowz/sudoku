class UserPreference {
  final bool enableSound;
  final String language; // 'en' or 'zh_hant'
  final bool enableErrorCount;

  UserPreference({this.enableSound = true, this.language = 'en', this.enableErrorCount = true});

  UserPreference copyWith({bool? enableSound, String? language, bool? enableErrorCount}) {
    return UserPreference(
      enableSound: enableSound ?? this.enableSound,
      language: language ?? this.language,
      enableErrorCount: enableErrorCount ?? this.enableErrorCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {'enable_sound': enableSound ? 1 : 0, 'language': language, 'enable_error_count': enableErrorCount ? 1 : 0};
  }

  factory UserPreference.fromMap(Map<String, dynamic> map) {
    return UserPreference(
      enableSound: map['enable_sound'] == null ? true : (map['enable_sound'] as int) == 1,
      language: (map['language'] as String?) ?? 'en',
      enableErrorCount: map['enable_error_count'] == null ? true : (map['enable_error_count'] as int) == 1,
    );
  }
}
