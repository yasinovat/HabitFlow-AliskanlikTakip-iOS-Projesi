from flask import Blueprint, jsonify
from models import Habit, HabitProgress
from datetime import datetime, timedelta
from flask_jwt_extended import jwt_required, get_jwt_identity

stats_bp = Blueprint("stats", __name__)


@stats_bp.route("/stats/weekly/per_habit", methods=["GET"])
@jwt_required()
def weekly_stats_per_habit():
    """
    Get Weekly Statistics for All Habits
    ---
    tags:
      - Statistics
    security:
      - Bearer: []
    responses:
      200:
        description: Weekly statistics for all user habits
        schema:
          type: array
          items:
            type: object
            properties:
              habit_id:
                type: integer
              title:
                type: string
              target:
                type: number
              days:
                type: array
                items:
                  type: object
                  properties:
                    date:
                      type: string
                    progress:
                      type: number
    """
    user_id = int(get_jwt_identity())
    today = datetime.now()

    habits = Habit.query.filter_by(user_id=user_id).all()
    result = []

    for habit in habits:
        habit_data = {
            "habit_id": habit.id,
            "title": habit.title,
            "target": habit.target_value,
            "days": []
        }

        for i in range(7):
            day = (today - timedelta(days=i)).strftime("%Y-%m-%d")

            progress = HabitProgress.query.filter_by(
                habit_id=habit.id,
                date=day
            ).first()

            habit_data["days"].append({
                "date": day,
                "progress": progress.progress_value if progress else 0
            })

        result.append(habit_data)

    return jsonify(result), 200





