import 'package:flutter_test/flutter_test.dart';
import 'package:daisy_days/models/mood_entry.dart';

void main() {
  test('MoodEntry survives a JSON round trip', () {
    final entry = MoodEntry(
      id: '1',
      mood: 'Happy',
      reflection: 'A good day',
      date: DateTime(2026, 11, 27).toIso8601String(),
    );

    final restored = MoodEntry.fromJson(entry.toJson());

    expect(restored.id, '1');
    expect(restored.mood, 'Happy');
    expect(restored.reflection, 'A good day');
  });
}