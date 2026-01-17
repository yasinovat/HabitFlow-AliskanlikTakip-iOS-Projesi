class WeeklyStatsItem {
  final int habitId;
  final String title;
  final String date;
  final int completed;
  final int total;

  WeeklyStatsItem({
    required this.habitId,
    required this.title,
    required this.date,
    required this.completed,
    required this.total,
  });

  factory WeeklyStatsItem.fromJson(Map<String, dynamic> json) {
    return WeeklyStatsItem(
      habitId: json["habit_id"],
      title: json["title"],
      date: json["date"],
      completed: json["completed"],
      total: json["total"],
    );
  }
}

