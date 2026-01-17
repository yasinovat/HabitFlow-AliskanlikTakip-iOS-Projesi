import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/habit.dart';
import '../services/api_service.dart';
import '../main.dart';

class HabitDetailScreen extends StatefulWidget {
  final Habit habit;

  const HabitDetailScreen({super.key, required this.habit});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  int progressValue = 0;
  List<int> last7Days = List.filled(7, 0);

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final api = context.read<ApiService>();

    final today = await api.getTodayProgress(widget.habit.id);
    final week = await api.getLast7Progress(widget.habit.id);

    if (!mounted) return;

    setState(() {
      progressValue = today;
      last7Days = week;
    });
  }

  /// HEDEF TAMAMLANINCA ÇAPRAZ PLATFORM BİLDİRİM
  Future<void> _showSuccessNotification() async {
    final prefs = await SharedPreferences.getInstance();
    final key = "habit_done_${widget.habit.id}";
    final today = DateTime.now().toString().substring(0, 10);

    /// Aynı gün tekrar bildirim göstermesin
    final last = prefs.getString(key);
    if (last == today) return;

    await prefs.setString(key, today);

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      "habit_channel",
      "Habit Notifications",
      channelDescription: "Hedef tamamlandığında bildirim gönderir",
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    await flutterLocalNotificationsPlugin.show(
      0,
      "Tebrikler 🎉",
      "\"${widget.habit.title}\" hedefini bugün tamamladın!",
      platformDetails,
    );
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;
    final api = context.read<ApiService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(habit.title),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(habit.title,
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(habit.description ?? "Açıklama yok"),
                    const SizedBox(height: 12),
                    Text("Hedef: ${habit.targetValue} ${habit.unit}"),
                  ]),
            ),
          ),

          const SizedBox(height: 24),

          Text("Bugünkü İlerleme",
              style: Theme.of(context).textTheme.titleMedium),

          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: habit.targetValue == 0
                ? 0
                : progressValue / habit.targetValue,
            minHeight: 10,
          ),

          const SizedBox(height: 6),

          Text("$progressValue / ${habit.targetValue} ${habit.unit}"),

          const SizedBox(height: 20),

          Slider(
            value: progressValue.toDouble(),
            min: 0,
            max: habit.targetValue.toDouble(),
            divisions: habit.targetValue,
            label: "$progressValue",
            onChanged: (v) => setState(() => progressValue = v.toInt()),
          ),

          ElevatedButton(
            onPressed: () async {
              final ok = await api.addProgress(habit.id, progressValue);

              if (ok) {
                await _loadProgress();

                ///  HEDEFE ULAŞTI MI
                if (progressValue >= habit.targetValue) {
                  await _showSuccessNotification();
                }
              }
            },
            child: const Text("Kaydet"),
          ),

          const SizedBox(height: 30),

          Text("Son 7 Gün",
              style: Theme.of(context).textTheme.titleMedium),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final value = last7Days[i];
              final max = habit.targetValue;

              return Column(
                children: [
                  Container(
                    width: 20,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: 20,
                        height: max == 0 ? 0 : 80 * value / max,
                        decoration: BoxDecoration(
                          color: Colors.deepPurple,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text("G${i + 1}",
                      style: const TextStyle(fontSize: 12)),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}




