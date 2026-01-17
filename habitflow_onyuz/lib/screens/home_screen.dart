import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';
import '../services/api_service.dart';
import 'habit_detail_screen.dart';
import 'create_habit_screen.dart';
import 'edit_habit_screen.dart';
import 'login_screen.dart';
import '../theme_notifier.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Habit>> habitsFuture;

  /// Stats ekranındaki ile aynı renk paleti
  final List<Color> colors = [
    Colors.deepPurple,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.red,
    Colors.pink,
    Colors.teal,
  ];

  Color getSoftColor(int habitId) {
    final base = colors[habitId % colors.length];
    return base.withOpacity(0.18); // Soft görünüm
  }

  @override
  void initState() {
    super.initState();
    _reloadHabits();
  }

  void _reloadHabits() {
    habitsFuture = context.read<ApiService>().getHabits();
    setState(() {});
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("HabitFlow"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.wb_sunny_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () {
              context.read<ThemeNotifier>().toggleTheme();
            },
          ),

          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Çıkış Yap",
            onPressed: _logout,
          )
        ],
      ),
      // Alışkanlık listesi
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
          final screenWidth = MediaQuery.of(context).size.width;
          final isCompact = screenWidth < 600;

          return ListView.builder(
            padding: EdgeInsets.all(isCompact ? 12 : 16),
            itemCount: habits.length,
            itemBuilder: (context, index) {
              final habit = habits[index];
              final baseColor = colors[habit.id % colors.length];

              return Card(
                elevation: 3,
                margin: EdgeInsets.only(bottom: isCompact ? 10 : 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [
                        baseColor.withOpacity(0.15),
                        baseColor.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 12 : 16,
                      vertical: isCompact ? 8 : 12,
                    ),
                    leading: Container(
                      width: isCompact ? 48 : 56,
                      height: isCompact ? 48 : 56,
                      decoration: BoxDecoration(
                        color: baseColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.check_circle_outline,
                        color: baseColor,
                        size: isCompact ? 24 : 28,
                      ),
                    ),
                    title: Text(
                      habit.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isCompact ? 15 : 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.flag_outlined,
                            size: isCompact ? 14 : 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Hedef: ${habit.targetValue} ${habit.unit}",
                            style: TextStyle(
                              fontSize: isCompact ? 12 : 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        color: baseColor,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (value) async {
                        if (value == "details") {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HabitDetailScreen(habit: habit),
                            ),
                          );
                          if (result == true) _reloadHabits();
                        }

                        if (value == "edit") {
                          final updated = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditHabitScreen(habit: habit),
                            ),
                          );
                          if (updated == true) _reloadHabits();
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
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text("İptal"),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  child: const Text("Sil"),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            final ok = await api.deleteHabit(habit.id);
                            if (ok) _reloadHabits();
                          }
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: "details",
                          child: Row(
                            children: [
                              Icon(Icons.visibility),
                              SizedBox(width: 12),
                              Text("Detaylar"),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: "edit",
                          child: Row(
                            children: [
                              Icon(Icons.edit),
                              SizedBox(width: 12),
                              Text("Düzenle"),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: "delete",
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: Colors.red),
                              SizedBox(width: 12),
                              Text(
                                "Sil",
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Yeni Alışkanlık'),
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateHabitScreen()),
          );
          if (created == true) _reloadHabits();
        },
      ),
    );
  }
}


