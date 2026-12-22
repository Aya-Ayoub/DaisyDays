
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';
import '../models/mood_entry.dart';

class AppState extends ChangeNotifier {
  static const String _habitsKey = 'daisy_days_habits';
  static const String _moodEntriesKey = 'daisy_days_mood_entries';

  List<Habit> _habits = _starterHabits();
  List<MoodEntry> _moodEntries = [];

  List<Habit> get habits => List.unmodifiable(_habits);
  List<MoodEntry> get moodEntries => List.unmodifiable(_moodEntries);

  static List<Habit> _starterHabits() => [
        Habit(
          id: 'starter-water',
          title: 'Drink a glass of water',
          iconCodePoint: Icons.water_drop_rounded.codePoint,
        ),
        Habit(
          id: 'starter-break',
          title: 'Take a little screen break',
          iconCodePoint: Icons.spa_rounded.codePoint,
        ),
        Habit(
          id: 'starter-self-care',
          title: 'Spend time on myself',
          iconCodePoint: Icons.favorite_rounded.codePoint,
        ),
        Habit(
          id: 'starter-gratitude',
          title: 'Write down three things I am grateful for',
          iconCodePoint: Icons.edit_note_rounded.codePoint,
        ),
      ];

  Future<void> loadData() async {
    final preferences = await SharedPreferences.getInstance();
    final savedHabits = preferences.getString(_habitsKey);
    final savedMoodEntries = preferences.getString(_moodEntriesKey);

    if (savedHabits != null) {
      final decoded = jsonDecode(savedHabits) as List<dynamic>;
      _habits = decoded
          .map((item) => Habit.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList();
    } else {
      await _saveHabits();
    }

    if (savedMoodEntries != null) {
      final decoded = jsonDecode(savedMoodEntries) as List<dynamic>;
      _moodEntries = decoded
          .map((item) => MoodEntry.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList();
    }

    notifyListeners();
  }

  Future<void> addHabit(String title, int iconCodePoint) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;

    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: cleanTitle,
        iconCodePoint: iconCodePoint,
      ),
    );

    await _saveHabits();
    notifyListeners();
  }

  Future<void> toggleHabit(String id) async {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;

    _habits[index].isCompleted = !_habits[index].isCompleted;
    await _saveHabits();
    notifyListeners();
  }

  // Deletes a habit and returns its original position.
  Future<int?> deleteHabit(String id) async {
    final index = _habits.indexWhere((habit) => habit.id == id);

    if (index == -1) return null;

    _habits.removeAt(index);

    await _saveHabits();
    notifyListeners();

    return index;
  }

  // Restores a deleted habit to its original position.
  Future<void> restoreHabit(Habit habit, int index) async {
    if (_habits.any((item) => item.id == habit.id)) return;

    final safeIndex = index.clamp(0, _habits.length);

    _habits.insert(safeIndex, habit);

    await _saveHabits();
    notifyListeners();
  }

  Future<void> addMoodEntry(String mood, String reflection) async {
    final cleanMood = mood.trim();
    final cleanReflection = reflection.trim();
    if (cleanMood.isEmpty) return;

    _moodEntries.insert(
      0,
      MoodEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        mood: cleanMood,
        reflection: cleanReflection,
        date: DateTime.now().toIso8601String(),
      ),
    );

    await _saveMoodEntries();
    notifyListeners();
  }

  Future<void> _saveHabits() async {
    final preferences = await SharedPreferences.getInstance();
    final data = jsonEncode(_habits.map((habit) => habit.toJson()).toList());
    await preferences.setString(_habitsKey, data);
  }

  Future<void> _saveMoodEntries() async {
    final preferences = await SharedPreferences.getInstance();
    final data = jsonEncode(
      _moodEntries.map((entry) => entry.toJson()).toList(),
    );
    await preferences.setString(_moodEntriesKey, data);
  }
}
