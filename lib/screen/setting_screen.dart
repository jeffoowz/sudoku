import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:sudoku/constant/app_theme.dart';
import 'package:sudoku/model/user_preference.dart';
import 'package:sudoku/repository/user_preference_repository.dart';
import 'package:sudoku/util/app_localizations.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final UserPreferenceRepository _preferenceRepository = UserPreferenceRepository();
  UserPreference _preference = UserPreference();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final pref = await _preferenceRepository.getPreferences();
    if (mounted) {
      setState(() {
        _preference = pref;
        _isLoading = false;
      });
    }
  }

  Future<void> _updatePreference(UserPreference newPref) async {
    setState(() {
      _preference = newPref;
    });
    await _preferenceRepository.savePreferences(newPref);
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.tr('select_language')),
        children: [
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
              _updatePreference(_preference.copyWith(language: 'en'));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
              child: Row(
                children: [
                  const Text('English', style: TextStyle(fontSize: 16)),
                  if (_preference.language == 'en') ...[const Spacer(), const Icon(Icons.check, color: AppTheme.primary)],
                ],
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
              _updatePreference(_preference.copyWith(language: 'zh_Hant'));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
              child: Row(
                children: [
                  const Text('繁體中文', style: TextStyle(fontSize: 16)),
                  if (_preference.language == 'zh_Hant') ...[const Spacer(), const Icon(Icons.check, color: AppTheme.primary)],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageDisplayName = _preference.language == 'zh_Hant' ? '繁體中文' : 'English';
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('settings'), style: const TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          tooltip: 'Back to Main Screen',
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go('/');
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.volume_up, color: AppTheme.primary),
                        title: Text(context.tr('enable_sound'), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(context.tr('enable_sound_desc')),
                        value: _preference.enableSound,
                        onChanged: (value) {
                          _updatePreference(_preference.copyWith(enableSound: value));
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.language, color: AppTheme.primary),
                        title: Text(context.tr('language'), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(languageDisplayName),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: _showLanguageDialog,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.error_outline, color: AppTheme.primary),
                        title: Text(context.tr('error_count_limit'), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(context.tr('error_count_limit_desc')),
                        value: _preference.enableErrorCount,
                        onChanged: (value) {
                          _updatePreference(_preference.copyWith(enableErrorCount: value));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
