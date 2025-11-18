import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/habit.dart';
import '../models/daily_stats.dart';
import '../models/weekly_stats_item.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:5000';

  
  //  Alışkanlık Listele
  
  Future<List<Habit>> getHabits() async {
    final response = await http.get(Uri.parse('$baseUrl/habits'));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Habit.fromJson(e)).toList();
    } else {
      throw Exception('Alışkanlıklar alınamadı.');
    }
  }

 
  // Alışkanlık Oluştur
  
  Future<bool> createHabit({
    required String title,
    required String? description,
    required int targetValue,
    required String unit,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/habits'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "title": title,
        "description": description,
        "target_value": targetValue,
        "unit": unit,
      }),
    );

    return response.statusCode == 201;
  }

  
  // Alışkanlık Güncelle (PUT)

  Future<bool> updateHabit({
    required int id,
    required String title,
    required String? description,
    required int targetValue,
    required String unit,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/habits/$id'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "title": title,
        "description": description,
        "target_value": targetValue,
        "unit": unit,
      }),
    );

    return response.statusCode == 200;
  }

  
  // Alışkanlık Sil (DELETE)
  
  Future<bool> deleteHabit(int habitId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/habits/$habitId'),
    );

    return response.statusCode == 200;
  }


  // Günlük İstatistik
 
  Future<DailyStats> getTodayStats() async {
    final response = await http.get(Uri.parse('$baseUrl/stats/today'));

    if (response.statusCode == 200) {
      return DailyStats.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Günlük istatistik alınamadı.');
    }
  }

  
  // Haftalık İstatistik
  
  Future<List<WeeklyStatsItem>> getWeeklyStats() async {
    final response = await http.get(Uri.parse('$baseUrl/stats/weekly'));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => WeeklyStatsItem.fromJson(e)).toList();
    } else {
      throw Exception('Haftalık istatistik alınamadı.');
    }
  }

  
  // Bugünkü ilerleme
 
  Future<int> getTodayProgress(int habitId) async {
    final response =
        await http.get(Uri.parse('$baseUrl/progress/today/$habitId'));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json["progress_value"] ?? 0;
    } else {
      throw Exception("Progress alınamadı");
    }
  }


  // İlerleme Ekle
  
  Future<bool> addProgress(int habitId, int addValue) async {
    final response = await http.post(
      Uri.parse('$baseUrl/progress/add'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "habit_id": habitId,
        "add_value": addValue,
      }),
    );

    return response.statusCode == 200;
  }

  
  // Son 7 Gün Progress
  
  Future<List<int>> getLast7Progress(int habitId) async {
    final response =
        await http.get(Uri.parse('$baseUrl/progress/last7/$habitId'));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data.map((e) => e["progress_value"] as int).toList();
    } else {
      throw Exception("7 günlük progress alınamadı");
    }
  }
}


  


