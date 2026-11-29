import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sudoku/constant/app_theme.dart';
import 'package:sudoku/model/game_statistic.dart';
import 'package:sudoku/model/submission.dart';
import 'package:sudoku/repository/submission_repository.dart';
import 'package:sudoku/widget/dialog/start_new_game_dialog.dart';

class StatisticScreen extends StatefulWidget {
  const StatisticScreen({super.key});

  @override
  State<StatisticScreen> createState() => _StatisticScreenState();
}

class _StatisticScreenState extends State<StatisticScreen> {
  final SubmissionRepository _repository = SubmissionRepository();

  String _selectedDifficulty = 'ALL';
  bool _isLoading = true;
  GameStatistics? _statistics;
  List<Submission> _recentSubmissions = [];

  final List<Map<String, String>> _difficultyOptions = [
    {'key': 'ALL', 'label': 'All'},
    {'key': 'EASY', 'label': 'Easy'},
    {'key': 'MEDIUM', 'label': 'Medium'},
    {'key': 'HARD', 'label': 'Hard'},
    {'key': 'EXPERT', 'label': 'Expert'},
    {'key': 'MASTER', 'label': 'Master'},
    {'key': 'EXTREMELY_HARD', 'label': 'Extreme'},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    final stats = await _repository.getStatistics(difficulty: _selectedDifficulty);
    final history = await _repository.getSubmissions(difficulty: _selectedDifficulty, limit: 3);

    if (mounted) {
      setState(() {
        _statistics = stats;
        _recentSubmissions = history;
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmReset() async {
    final String label = _difficultyOptions.firstWhere((opt) => opt['key'] == _selectedDifficulty, orElse: () => {'label': 'All'})['label']!;

    final bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Statistics'),
        content: Text('Are you sure you want to reset statistics for "$label"? This will delete all recorded submissions for this filter.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (result == true) {
      await _repository.clearStatistics(difficulty: _selectedDifficulty);
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Statistics', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          tooltip: 'Back to Main Screen',
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go('/');
          },
        ),
        actions: [IconButton(tooltip: 'Reset Statistics', icon: const Icon(Icons.delete_outline), onPressed: _confirmReset)],
      ),
      body: Column(
        children: [
          _buildDifficultySelector(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadData,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16.0),
                      child: _statistics == null || _statistics!.gamesStarted == 0
                          ? _buildEmptyState()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildWinRateCard(),
                                const SizedBox(height: 16),
                                _buildStatsGrid(),
                                const SizedBox(height: 24),
                                _buildHistoryHeader(),
                                const SizedBox(height: 8),
                                _buildHistoryList(),
                              ],
                            ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultySelector() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        itemCount: _difficultyOptions.length,
        itemBuilder: (context, index) {
          final option = _difficultyOptions[index];
          final isSelected = _selectedDifficulty == option['key'];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: ChoiceChip(
              label: Text(
                option['label']!,
                style: TextStyle(color: isSelected ? Colors.white : AppTheme.textPrimary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
              ),
              selected: isSelected,
              selectedColor: AppTheme.primary,
              backgroundColor: Colors.white,
              side: BorderSide(color: isSelected ? AppTheme.primary : AppTheme.border),
              onSelected: (selected) {
                if (selected && _selectedDifficulty != option['key']) {
                  setState(() {
                    _selectedDifficulty = option['key']!;
                  });
                  _loadData();
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildWinRateCard() {
    final stats = _statistics!;
    final winRate = stats.winRate;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: stats.gamesStarted == 0 ? 0 : winRate / 100,
                    strokeWidth: 8,
                    backgroundColor: AppTheme.statistics,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                  ),
                  Center(
                    child: Text(
                      '${winRate.toStringAsFixed(0)}%',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Win Rate',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text('${stats.gamesWon} won out of ${stats.gamesStarted} games played', style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    final stats = _statistics!;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatTile(icon: Icons.play_circle_fill_outlined, iconColor: Colors.blue, label: 'Games Started', value: '${stats.gamesStarted}'),
        _buildStatTile(icon: Icons.emoji_events_outlined, iconColor: Colors.amber.shade700, label: 'Games Won', value: '${stats.gamesWon}'),
        _buildStatTile(icon: Icons.pause_circle_outline, iconColor: Colors.orange, label: 'Uncompleted', value: '${stats.uncompletedGames}'),
        _buildStatTile(icon: Icons.stars_outlined, iconColor: Colors.purple, label: 'Flawless Wins', value: '${stats.flawlessWins}'),
        _buildStatTile(icon: Icons.timer_outlined, iconColor: Colors.green, label: 'Best Time', value: stats.formattedBestTime),
        _buildStatTile(icon: Icons.speed_outlined, iconColor: Colors.deepOrange, label: 'Average Time', value: stats.formattedAverageTime),
      ],
    );
  }

  Widget _buildStatTile({required IconData icon, required Color iconColor, required String label, required String value}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Recent Submissions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        Text('Total: ${_recentSubmissions.length}', style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildHistoryList() {
    if (_recentSubmissions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24.0),
        child: Center(
          child: Text('No submission history available.', style: TextStyle(color: AppTheme.textSecondary)),
        ),
      );
    }

    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _recentSubmissions.length,
      itemBuilder: (context, index) {
        final sub = _recentSubmissions[index];
        final formattedDate = dateFormat.format(sub.finishedTime);
        final formattedDuration = GameStatistics.formatSeconds(sub.durationInSeconds);
        final difficultyLabel = _difficultyOptions.firstWhere(
          (opt) => opt['key'] == sub.difficulty.toUpperCase(),
          orElse: () => {'label': sub.difficulty},
        )['label']!;

        final IconData resultIcon = sub.isWon ? Icons.check_circle : (sub.isCompleted ? Icons.cancel : Icons.pause_circle_outline);
        final Color resultColor = sub.isWon ? Colors.green : (sub.isCompleted ? Colors.red : Colors.orange);
        final String resultText = sub.isWon ? 'Won' : (sub.isCompleted ? 'Failed' : 'Uncompleted');

        return Card(
          margin: const EdgeInsets.only(bottom: 8.0),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            leading: Icon(resultIcon, color: resultColor, size: 32),
            title: Row(
              children: [
                Text(difficultyLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                if (sub.isFlawlessWin) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(4)),
                    child: const Text(
                      'Flawless',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Text(
              '$formattedDate  •  Mistakes: ${sub.mistakeCount}/${sub.maxMistakeAllowed}',
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formattedDuration,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary),
                ),
                Text(
                  resultText,
                  style: TextStyle(fontSize: 12, color: resultColor, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final String label = _difficultyOptions.firstWhere((opt) => opt['key'] == _selectedDifficulty, orElse: () => {'label': 'All'})['label']!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart_outlined, size: 80, color: AppTheme.border),
            const SizedBox(height: 16),
            Text(
              'No Statistics for "$label"',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Complete a Sudoku puzzle to record your statistics and track your progress!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start New Game'),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder: (BuildContext context) {
                    return const StartNewGameDialog();
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
