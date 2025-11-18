from flask import Blueprint, jsonify
from models import Habit, HabitProgress
from datetime import datetime, timedelta
from db import db

stats_bp = Blueprint("stats", __name__)

def today_date():
    return datetime.now().strftime("%Y-%m-%d")



# Günlük Özet

@stats_bp.route("/stats/today", methods=["GET"])
def daily_stats():
    date = today_date()

    habits = Habit.query.all()
    progress_records = HabitProgress.query.filter_by(date=date).all()

    total_habits = len(habits)

    # Kaç alışkanlık tamamlandı?
    completed_habits = 0
    for habit in habits:
        pr = HabitProgress.query.filter_by(habit_id=habit.id, date=date).first()
        if pr and pr.progress_value >= habit.target_value:
            completed_habits += 1

    # Oran hesabı
    completion_rate = completed_habits / total_habits if total_habits > 0 else 0

    return jsonify({
        "date": date,
        "total_habits": total_habits,
        "completed_habits": completed_habits,
        "completion_rate": round(completion_rate, 2),
    }), 200



#  Haftalık İstatistikler

@stats_bp.route("/stats/weekly", methods=["GET"])
def weekly_stats():
    today = datetime.now()
    result = []

    habits = Habit.query.all()
    total_target_all = sum(h.target_value for h in habits)  # Günlük toplam hedef

    for i in range(7):
        day = today - timedelta(days=i)
        date_str = day.strftime("%Y-%m-%d")

        progress_records = HabitProgress.query.filter_by(date=date_str).all()
        total_progress_day = sum(p.progress_value for p in progress_records)

        # 0–1 arası bir oran
        if total_target_all == 0:
            completion_rate = 0
        else:
            completion_rate = min(1, total_progress_day / total_target_all)

        result.append({
            "date": date_str,
            "completed": int(total_progress_day),
            "total": int(total_target_all),
            "completion_rate": round(completion_rate, 2),
        })

    # Günleri 09 – 15 şeklinde soldan sağa görmek için:
    result.reverse()

    return jsonify(result), 200


