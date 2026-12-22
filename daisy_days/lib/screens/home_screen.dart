
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final List<String> _dailyTasks = [
    'Drink a glass of water',
    'Take a little screen break',
    'Spend time on myself',
  ];

  final List<bool> _completedTasks = [false, false, false];

  String _quote =
      'You do not have to do everything today. Taking care of yourself is enough.';
  String _quoteAuthor = 'Daisy Days';
  bool _isLoadingQuote = false;
  String? _quoteError;

  late final AnimationController _entryController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  int get _completedCount =>
      _completedTasks.where((completed) => completed).length;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeIn,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: Curves.easeOutCubic,
      ),
    );

    _entryController.forward();
    _fetchQuote();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  Future<void> _fetchQuote() async {
    setState(() {
      _isLoadingQuote = true;
      _quoteError = null;
    });

    try {
      final response = await http
          .get(Uri.parse('https://dummyjson.com/quotes/random'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Failed to load quote');
      }

      final decoded = jsonDecode(response.body);
      final quote = decoded['quote'] as String?;
      final author = decoded['author'] as String?;

      if (quote == null || author == null) {
        throw Exception('Unexpected response');
      }

      if (!mounted) return;

      setState(() {
        _quote = quote;
        _quoteAuthor = author;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _quoteError =
              "Couldn't load today's quote. Showing a fallback message 🌷";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingQuote = false;
        });
      }
    }
  }

  void _toggleTask(int index) {
    setState(() {
      _completedTasks[index] = !_completedTasks[index];
    });
  }

  void _deleteTask(int index) {
    final deletedTask = _dailyTasks[index];
    final wasCompleted = _completedTasks[index];

    setState(() {
      _dailyTasks.removeAt(index);
      _completedTasks.removeAt(index);
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Goal deleted 🌷'),
        backgroundColor: AppTheme.deepRose,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _dailyTasks.insert(index, deletedTask);
              _completedTasks.insert(index, wasCompleted);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double progress = _dailyTasks.isEmpty
        ? 0.0
        : _completedCount / _dailyTasks.length;

    return SafeArea(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopBar(),
                const SizedBox(height: 28),
                const Text(
                  'A little space just for you 🌷',
                  style: TextStyle(
                    color: AppTheme.softBrown,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Hello, lovely!',
                  style: TextStyle(
                    color: AppTheme.deepRose,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 22),
                _buildProgressCard(progress),
                const SizedBox(height: 28),
                _buildSectionHeading(
                  'Your little goals',
                  'Small steps count',
                ),
                const SizedBox(height: 14),
                _buildTaskList(),
                const SizedBox(height: 24),
                _buildQuoteCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: AppTheme.palePink,
            borderRadius: BorderRadius.circular(17),
          ),
          child: const Icon(
            Icons.local_florist_rounded,
            color: AppTheme.deepRose,
            size: 27,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DAISY DAYS',
                style: TextStyle(
                  color: AppTheme.deepRose,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  letterSpacing: 1.4,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Your daily dose of self-care',
                style: TextStyle(
                  color: AppTheme.softBrown,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.wb_sunny_outlined,
          color: AppTheme.deepRose,
          size: 25,
        ),
      ],
    );
  }

  Widget _buildProgressCard(double progress) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF9DCE5),
            Color(0xFFFFEEF2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Today is yours to bloom',
                  style: TextStyle(
                    color: AppTheme.deepRose,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Icon(
                Icons.local_florist_rounded,
                color: AppTheme.deepRose,
                size: 30,
              ),
            ],
          ),
          const SizedBox(height: 9),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              'You have completed $_completedCount '
              'of ${_dailyTasks.length} little rituals.',
              key: ValueKey('$_completedCount-${_dailyTasks.length}'),
              style: const TextStyle(
                color: AppTheme.softBrown,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 17),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeInOut,
              builder: (context, animatedProgress, child) {
                return LinearProgressIndicator(
                  value: animatedProgress,
                  minHeight: 9,
                  backgroundColor: Colors.white.withValues(alpha: 0.8),
                  color: AppTheme.deepRose,
                );
              },
            ),
          ),
          const SizedBox(height: 9),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              '${(progress * 100).round()}% of your daily rituals complete',
              key: ValueKey(progress),
              style: const TextStyle(
                color: AppTheme.deepRose,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppTheme.softBrown,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppTheme.deepRose,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildTaskList() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 8,
        ),
        child: _dailyTasks.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'All your goals are cleared 🌷',
                  style: TextStyle(color: AppTheme.softBrown),
                ),
              )
            : Column(
                children: List.generate(_dailyTasks.length, (index) {
                  final bool isCompleted = _completedTasks[index];

                  return Column(
                    children: [
                      Dismissible(
                        key: ValueKey(_dailyTasks[index]),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 18),
                          decoration: BoxDecoration(
                            color: AppTheme.deepRose,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        onDismissed: (_) => _deleteTask(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? AppTheme.palePink.withValues(alpha: 0.45)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: IconButton(
                                tooltip: isCompleted
                                    ? 'Mark as incomplete'
                                    : 'Mark as complete',
                                onPressed: () => _toggleTask(index),
                                icon: AnimatedSwitcher(
                                  duration:
                                      const Duration(milliseconds: 250),
                                  transitionBuilder: (child, animation) {
                                    return ScaleTransition(
                                      scale: animation,
                                      child: FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Icon(
                                    isCompleted
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    key: ValueKey(isCompleted),
                                    color: isCompleted
                                        ? AppTheme.deepRose
                                        : AppTheme.blushPink,
                                    size: 27,
                                  ),
                                ),
                              ),
                              title: AnimatedDefaultTextStyle(
                                duration:
                                    const Duration(milliseconds: 250),
                                style: TextStyle(
                                  color: AppTheme.softBrown,
                                  fontSize: 13,
                                  decoration: isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                                child: Text(_dailyTasks[index]),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppTheme.blushPink,
                              ),
                              onTap: () => _toggleTask(index),
                            ),
                          ),
                        ),
                      ),
                      if (index != _dailyTasks.length - 1)
                        const Divider(
                          height: 1,
                          color: AppTheme.palePink,
                        ),
                    ],
                  );
                }),
              ),
      ),
    );
  }

  Widget _buildQuoteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF4EAE4),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.favorite_rounded,
            color: AppTheme.deepRose,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'A gentle reminder',
                        style: TextStyle(
                          color: AppTheme.deepRose,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh quote',
                      onPressed: _isLoadingQuote ? null : _fetchQuote,
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: AppTheme.deepRose,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: _isLoadingQuote
                      ? const Center(
                          key: ValueKey('loading'),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: CircularProgressIndicator(
                              color: AppTheme.deepRose,
                            ),
                          ),
                        )
                      : Column(
                          key: ValueKey(_quote),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '"$_quote"',
                              style: const TextStyle(
                                color: AppTheme.softBrown,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '- $_quoteAuthor',
                              style: const TextStyle(
                                color: AppTheme.deepRose,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (_quoteError != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _quoteError!,
                                style: const TextStyle(
                                  color: AppTheme.softBrown,
                                  fontSize: 11,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
