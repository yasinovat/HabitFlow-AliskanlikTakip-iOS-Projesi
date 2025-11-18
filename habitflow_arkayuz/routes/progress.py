from flask import Blueprint, request, jsonify
from db import db
from models import Habit, HabitProgress
from datetime import datetime, timedelta

# TÜM ROTALARIN PREFIX’İ BURADA VERİLİYOR
progress_bp = Blueprint("progress", __name__, url_prefix="/progress")

def today_date():
    return datetime.now().strftime("%Y-%m-%d")


# BUGÜNKÜ İLERLEME

@progress_bp.route("/today/<int:habit_id>", methods=["GET"])
def get_today_progress(habit_id):
    date = today_date()

    progress = HabitProgress.query.filter_by(
        habit_id=habit_id,
        date=date
    ).first()

    if not progress:
        return jsonify({
            "habit_id": habit_id,
            "date": date,
            "progress_value": 0,
            "is_completed": False
        }), 200

    return jsonify(progress.to_dict()), 200



# İLERLEME EKLEME

@progress_bp.route("/add", methods=["POST"])
def add_progress():
    data = request.json
    habit_id = data.get("habit_id")
    add_value = data.get("add_value", 0)
    date = today_date()

    habit = Habit.query.get(habit_id)
    if not habit:
        return jsonify({"error": "Habit not found"}), 404

    progress = HabitProgress.query.filter_by(
        habit_id=habit_id,
        date=date
    ).first()

    if not progress:
        progress = HabitProgress(
            habit_id=habit_id,
            date=date,
            progress_value=0,
            is_completed=False
        )

    progress.progress_value += add_value

    if progress.progress_value >= habit.target_value:
        progress.progress_value = habit.target_value
        progress.is_completed = True

    db.session.add(progress)
    db.session.commit()

    return jsonify(progress.to_dict()), 200


# SON 7 GÜN

@progress_bp.route("/last7/<int:habit_id>", methods=["GET"])
def get_last7_days(habit_id):
    today = datetime.now()

    result = []
    for i in range(7):
        day = (today - timedelta(days=i)).strftime("%Y-%m-%d")
        progress = HabitProgress.query.filter_by(
            habit_id=habit_id, date=day
        ).first()

        result.append({
            "date": day,
            "progress_value": progress.progress_value if progress else 0
        })

    return jsonify(result[::-1]), 200
