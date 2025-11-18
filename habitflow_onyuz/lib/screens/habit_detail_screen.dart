import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../services/api_service.dart';

class HabitDetailScreen extends StatefulWidget {
  final Habit habit;

  const HabitDetailScreen({super.key, required this.habit});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  int progressValue = 0;
  List<int> last7Days = [0, 0, 0, 0, 0, 0, 0];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final api = context.read<ApiService>();

    final today = await api.getTodayProgress(widget.habit.id);
    final week = await api.getLast7Progress(widget.habit.id);

    setState(() {
      progressValue = today;
      last7Days = week;
    });
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;
    final api = context.read<ApiService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(habit.title),
        centerTitle: true,
        actions: [
          PopupMenuButton(
            onSelected: (value) async {
              if (value == "edit") {
                Navigator.pushNamed(
                  context,
                  "/editHabit",
                  arguments: habit,
                );
              }

              if (value == "delete") {
                final confirm = await showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text("Sil"),
                    content: const Text(
                        "Bu alışkanlığı silmek istediğine emin misin?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("İptal"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          "Sil",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  final success = await api.deleteHabit(habit.id);
                  if (success) {
                    Navigator.pop(context, true);
                  }
                }
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: "edit",
                child: Text("Düzenle"),
              ),
              PopupMenuItem(
                value: "delete",
                child: Text(
                  "Sil",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    habit.description ?? "Açıklama yok",
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 12),
                  Text("Hedef: ${habit.targetValue} ${habit.unit}"),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            "Bugünkü İlerleme",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: habit.targetValue == 0
                ? 0
                : progressValue / habit.targetValue,
            minHeight: 10,
          ),
          const SizedBox(height: 8),
          Text("$progressValue / ${habit.targetValue} ${habit.unit}"),

          const SizedBox(height: 24),

          Text(
            "İlerleme Ekle",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: progressValue.toDouble(),
            min: 0,
            max: habit.targetValue.toDouble(),
            divisions: habit.targetValue,
            label: "$progressValue",
            onChanged: (v) {
              setState(() => progressValue = v.toInt());
            },
          ),

          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () async {
              final ok = await api.addProgress(habit.id, progressValue);
              if (ok) {
                _loadProgress();
              }
            },
            child: const Text("Kaydet"),
          ),

          const SizedBox(height: 32),

          Text(
            "Son 7 Gün",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final value = last7Days[i];
              final max = habit.targetValue;

              return Column(
                children: [
                  Container(
                    width: 22,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: 22,
                        height: max == 0 ? 0 : (80 * value / max),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text("G${i + 1}", style: const TextStyle(fontSize: 12)),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

