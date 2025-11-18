class WeeklyStatsItem {
  final String date;
  final int completed;
  final int total;
  final double rate;

  WeeklyStatsItem({
    required this.date,
    required this.completed,
    required this.total,
    required this.rate,
  });

  factory WeeklyStatsItem.fromJson(Map<String, dynamic> json) {
    return WeeklyStatsItem(
      date: json['date'],
      completed: json['completed'],
      total: json['total'],
      rate: (json['completion_rate'] as num).toDouble(),
    );
  }
}
