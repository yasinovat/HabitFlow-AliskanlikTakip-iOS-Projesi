import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../services/api_service.dart';
import '../models/weekly_stats_item.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late Future<List<WeeklyStatsItem>> weeklyStatsFuture;

  @override
  void initState() {
    super.initState();
    weeklyStatsFuture = context.read<ApiService>().getWeeklyStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Haftalık İstatistikler"),
        centerTitle: true,
      ),
      body: FutureBuilder<List<WeeklyStatsItem>>(
        future: weeklyStatsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("İstatistik bulunamadı."));
          }

          final stats = snapshot.data!;

          // maksimum bar yüksekliği günün total hedefi olacak (örnek: 30)
          final maxTarget = stats.first.total.toDouble();

          return Padding(
            padding: const EdgeInsets.all(16),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),

                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index < 0 || index >= stats.length) {
                          return const SizedBox();
                        }
                        return Text(stats[index].date.substring(8));
                      },
                    ),
                  ),
                ),

                barGroups: List.generate(stats.length, (i) {
                  final item = stats[i];

                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: item.completed.toDouble(), // gerçek ilerleme
                        width: 22,
                        borderRadius: BorderRadius.circular(6),
                        color: Colors.deepPurple,
                      ),
                    ],
                  );
                }),

                // Y ekseninin max değeri target olsun (örnek: 30)
                maxY: maxTarget,
              ),
            ),
          );
        },
      ),
    );
  }
}

