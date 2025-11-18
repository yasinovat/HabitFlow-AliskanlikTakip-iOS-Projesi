import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../services/api_service.dart';
import 'habit_detail_screen.dart';
import 'create_habit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Habit>> habitsFuture;

  @override
  void initState() {
    super.initState();
    _reloadHabits();
  }

  void _reloadHabits() {
    habitsFuture = context.read<ApiService>().getHabits();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("HabitFlow"),
        centerTitle: true,
      ),

      body: FutureBuilder<List<Habit>>(
        future: habitsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Henüz alışkanlık eklemedin."));
          }

          final habits = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: habits.length,
            itemBuilder: (context, index) {
              final habit = habits[index];

              return Card(
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(habit.title),
                  subtitle: Text("${habit.targetValue} ${habit.unit}"),
                  trailing: const Icon(Icons.more_vert),

                  // DETAY SAYFASINA GİTME 
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HabitDetailScreen(habit: habit),
                      ),
                    );

                    // Düzenleme/silme sonrası sayfayı yenileme kısmı
                    if (result == true) {
                      _reloadHabits();
                    }
                  },
                ),
              );
            },
          );
        },
      ),

      // Yeni alışkanlık ekleme butonu
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateHabitScreen()),
          );

          if (created == true) {
            _reloadHabits();
          }
        },
      ),
    );
  }
}


