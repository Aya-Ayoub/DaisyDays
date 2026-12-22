
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../providers/app_state.dart';
import '../widgets/daily_reminder_card.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  final TextEditingController _habitController = TextEditingController();

  Future<void> _addHabit() async {
    final title = _habitController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit first 🌷')),
      );
      return;
    }

    final appState = context.read<AppState>();

    await appState.addHabit(
      title,
      Icons.check_circle_outline_rounded.codePoint,
    );

    if (!mounted) return;

    _habitController.clear();
    FocusScope.of(context).unfocus();
  }

  Future<void> _deleteHabit(String id) async {
    final appState = context.read<AppState>();

    // Keep the habit before deleting it so Undo can restore it.
    final habits = appState.habits;
    final index = habits.indexWhere((habit) => habit.id == id);

    if (index == -1) return;

    final habit = habits[index];
    final deletedIndex = await appState.deleteHabit(id);

    if (!mounted || deletedIndex == null) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Habit deleted 🌷'),
        backgroundColor: AppTheme.deepRose,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () {
            appState.restoreHabit(habit, deletedIndex);
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _habitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final habits = appState.habits;
    final completedCount = habits.where((habit) => habit.isCompleted).length;
    final progress = habits.isEmpty ? 0.0 : completedCount / habits.length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Little Habits 🌷',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepRose,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Small steps still count. Be gentle with yourself.',
              style: TextStyle(fontSize: 14, color: AppTheme.softBrown),
            ),
            const SizedBox(height: 22),

            // Daily progress card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.palePink,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.local_florist_rounded,
                        color: AppTheme.deepRose,
                        size: 30,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Your daily progress',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.deepRose,
                          ),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: progress * 100),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Text(
                            '${value.round()}%',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepRose,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: progress),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.easeInOutCubic,
                      builder: (context, value, child) {
                        return LinearProgressIndicator(
                          value: value,
                          minHeight: 10,
                          backgroundColor: Colors.white,
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(
                            AppTheme.deepRose,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      '$completedCount of ${habits.length} little habits completed',
                      key: ValueKey('$completedCount-${habits.length}'),
                      style: const TextStyle(
                        color: AppTheme.softBrown,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (habits.isNotEmpty && completedCount == habits.length)
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text(
                        'You did it! Be proud of yourself 💗',
                        style: TextStyle(
                          color: AppTheme.deepRose,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Daily reminder
            const DailyReminderCard(),
            const SizedBox(height: 26),

            const Text(
              "Today's self-care list",
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepRose,
              ),
            ),
            const SizedBox(height: 12),

            // Interactive habit checklist
            if (habits.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  'Your list is empty. Add a little habit below 🌼',
                  style: TextStyle(color: AppTheme.softBrown),
                ),
              ),

            ...habits.map((habit) {
              final isCompleted = habit.isCompleted;

              return Dismissible(
                key: ValueKey(habit.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.only(right: 22),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: AppTheme.deepRose,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                onDismissed: (_) {
                  _deleteHabit(habit.id);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppTheme.palePink.withValues(alpha: 0.65)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isCompleted
                          ? AppTheme.deepRose.withValues(alpha: 0.45)
                          : AppTheme.blushPink.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: CheckboxListTile(
                      value: isCompleted,
                      onChanged: (_) {
                        context.read<AppState>().toggleHabit(habit.id);
                      },
                      activeColor: AppTheme.deepRose,
                      controlAffinity: ListTileControlAffinity.leading,
                      secondary: Icon(
                        IconData(
                          habit.iconCodePoint,
                          fontFamily: 'MaterialIcons',
                        ),
                        color: AppTheme.deepRose,
                        size: 24,
                      ),
                      title: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                        child: Text(
                          habit.title,
                          key: ValueKey(isCompleted),
                          style: TextStyle(
                            color: AppTheme.softBrown,
                            fontSize: 14,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 18),
            const Text(
              'Add a little habit',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepRose,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _habitController,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => _addHabit(),
                    decoration: InputDecoration(
                      hintText: 'e.g. Read for 10 minutes',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: AppTheme.blushPink.withValues(alpha: 0.5),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: AppTheme.blushPink.withValues(alpha: 0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            const BorderSide(color: AppTheme.deepRose),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: _addHabit,
                  tooltip: 'Add habit',
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.deepRose,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Center(
              child: Text(
                'Remember: progress, not perfection 🌸',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.softBrown,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
