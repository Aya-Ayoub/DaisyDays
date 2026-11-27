class MoodEntry {
  final String id;
  final String mood;
  final String reflection;
  final String date;

  MoodEntry({
    required this.id,
    required this.mood,
    required this.reflection,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'mood': mood,
        'reflection': reflection,
        'date': date,
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        id: json['id'] as String,
        mood: json['mood'] as String,
        reflection: json['reflection'] as String,
        date: json['date'] as String,
      );
}