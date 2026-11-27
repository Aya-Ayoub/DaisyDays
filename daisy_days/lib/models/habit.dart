class Habit {
  final String id;
  final String title;
  final int iconCodePoint;
  bool isCompleted;

  Habit({
    required this.id,
    required this.title,
    required this.iconCodePoint,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'iconCodePoint': iconCodePoint,
        'isCompleted': isCompleted,
      };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        title: json['title'] as String,
        iconCodePoint: json['iconCodePoint'] as int,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}