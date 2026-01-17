from flask import Blueprint, request, jsonify
from db import db
from models import Habit, HabitProgress
from flask_jwt_extended import jwt_required, get_jwt_identity
from datetime import datetime, timedelta

progress_bp = Blueprint("progress", __name__, url_prefix="/progress")


def today():
    return datetime.now().strftime("%Y-%m-%d")


# BUGÜNKÜ İLERLEME
@progress_bp.route("/today/<int:habit_id>", methods=["GET"])
@jwt_required()
def today_progress(habit_id):
    """
    Get Today's Progress for a Habit
    ---
    tags:
      - Progress
    security:
      - Bearer: []
    parameters:
      - name: habit_id
        in: path
        type: integer
        required: true
        description: ID of the habit
    responses:
      200:
        description: Today's progress value
        schema:
          type: object
          properties:
            progress_value:
              type: number
    """
    date = today()
    progress = HabitProgress.query.filter_by(habit_id=habit_id, date=date).first()

    return jsonify({
        "progress_value": progress.progress_value if progress else 0
    }), 200


# İLERLEME KAYDET
@progress_bp.route("/add", methods=["POST"])
@jwt_required()
def add_progress():
    """
    Add/Update Progress for a Habit
    ---
    tags:
      - Progress
    security:
      - Bearer: []
    parameters:
      - name: body
        in: body
        required: true
        schema:
          type: object
          required:
            - habit_id
            - add_value
          properties:
            habit_id:
              type: integer
              example: 1
            add_value:
              type: number
              example: 5
    responses:
      200:
        description: Progress updated successfully
      404:
        description: Habit not found
    """
    data = request.json
    habit_id = data["habit_id"]
    new_value = data["add_value"]

    habit = Habit.query.get(habit_id)
    if not habit:
        return jsonify({"error": "habit not found"}), 404

    date = today()

    progress = HabitProgress.query.filter_by(habit_id=habit_id, date=date).first()

    if not progress:
        progress = HabitProgress(habit_id=habit_id, date=date)

    progress.progress_value = min(new_value, habit.target_value)

    db.session.add(progress)
    db.session.commit()

    return jsonify({"message": "ok"}), 200


# SON 7 GÜN
@progress_bp.route("/last7/<int:habit_id>", methods=["GET"])
@jwt_required()
def last7(habit_id):
    """
    Get Last 7 Days Progress for a Habit
    ---
    tags:
      - Progress
    security:
      - Bearer: []
    parameters:
      - name: habit_id
        in: path
        type: integer
        required: true
        description: ID of the habit
    responses:
      200:
        description: Progress data for last 7 days
        schema:
          type: array
          items:
            type: object
            properties:
              date:
                type: string
              progress_value:
                type: number
    """
    result = []
    today_ = datetime.now()

    for i in range(7):
        day = (today_ - timedelta(days=i)).strftime("%Y-%m-%d")
        p = HabitProgress.query.filter_by(habit_id=habit_id, date=day).first()

        result.append({
            "date": day,
            "progress_value": p.progress_value if p else 0
        })

    return jsonify(result[::-1]), 200

