class Habit {
  final int id;
  final String title;
  final String? description;
  final int targetValue;
  final String unit;

  Habit({
    required this.id,
    required this.title,
    this.description,
    required this.targetValue,
    required this.unit,
  });

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      targetValue: json['target_value'],
      unit: json['unit'],
    );
  }
}
