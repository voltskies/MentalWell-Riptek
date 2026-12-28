import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import 'journal_screen.dart';
import 'meditation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedMoodIndex = 1;

  final List<_Mood> _moods = [
    _Mood('Happy', Icons.sentiment_very_satisfied_rounded, AppColors.moodHappy),
    _Mood('Calm', Icons.sentiment_satisfied_rounded, AppColors.moodCalm),
    _Mood('Okay', Icons.sentiment_neutral_rounded, AppColors.moodOkay),
    _Mood(
      'Anxious',
      Icons.sentiment_dissatisfied_rounded,
      AppColors.moodAnxious,
    ),
    _Mood('Tired', Icons.bedtime_rounded, AppColors.moodTired),
  ];

  final List<_Activity> _activities = [
    _Activity(
      '4-7-8 Breathing',
      '3 min • Reduce stress',
      Icons.air_rounded,
    ),
    _Activity(
      'Gratitude Journal',
      '5 min • Write 3 good things',
      Icons.edit_note_rounded,
      isJournal: true,
    ),
    _Activity(
      'Evening Body Scan',
      '8 min • Better sleep',
      Icons.spa_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.backgroundTop, AppColors.background],
          stops: [0, 0.42],
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hi, Rossa 👋',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'How are you feeling today?',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _moods.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final mood = _moods[index];
                  final isSelected = _selectedMoodIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMoodIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 72,
                      decoration: BoxDecoration(
                        color: isSelected ? mood.color : AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            mood.icon,
                            color: isSelected ? Colors.white : mood.color,
                            size: 30,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            mood.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Recommended for you',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._activities.map(
              (activity) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => activity.isJournal
                            ? const JournalScreen()
                            : MeditationScreen(title: activity.title),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              activity.icon,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activity.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  activity.subtitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Mood {
  const _Mood(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class _Activity {
  const _Activity(this.title, this.subtitle, this.icon, {this.isJournal = false});

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isJournal;
}
