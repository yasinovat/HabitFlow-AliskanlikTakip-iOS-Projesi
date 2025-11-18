class DailyStats {
  final String date;
  final int totalHabits;
  final int completedHabits;
  final double completionRate;

  DailyStats({
    required this.date,
    required this.totalHabits,
    required this.completedHabits,
    required this.completionRate,
  });

  factory DailyStats.fromJson(Map<String, dynamic> json) {
    return DailyStats(
      date: json['date'],
      totalHabits: json['total_habits'],
      completedHabits: json['completed_habits'],
      completionRate: (json['completion_rate'] as num).toDouble(),
    );
  }
}

