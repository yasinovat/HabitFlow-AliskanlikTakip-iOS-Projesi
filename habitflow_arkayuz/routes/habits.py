from flask import Blueprint, request, jsonify
from db import db
from models import Habit, habit_to_dict

habits_bp = Blueprint("habits", __name__)



# Alışkanlık Oluştur (POST)

@habits_bp.route("/habits", methods=["POST"])
def add_habit():
    data = request.get_json() or {}

    title = data.get("title")
    description = data.get("description")
    target_value = data.get("target_value")
    unit = data.get("unit")

    if not title or target_value is None or not unit:
        return jsonify({"error": "title, target_value, unit zorunludur"}), 400

    habit = Habit(
        title=title,
        description=description,
        target_value=target_value,
        unit=unit
    )

    db.session.add(habit)
    db.session.commit()

    return jsonify(habit_to_dict(habit)), 201



# Alışkanlık Listele (GET)

@habits_bp.route("/habits", methods=["GET"])
def list_habits():
    habits = Habit.query.all()
    return jsonify([habit_to_dict(h) for h in habits]), 200



# Alışkanlık Güncelle (PUT)

@habits_bp.route("/habits/<int:habit_id>", methods=["PUT"])
def update_habit(habit_id):
    habit = Habit.query.get(habit_id)
    if not habit:
        return jsonify({"error": "Habit not found"}), 404

    data = request.json

    habit.title = data.get("title", habit.title)
    habit.description = data.get("description", habit.description)
    habit.target_value = data.get("target_value", habit.target_value)
    habit.unit = data.get("unit", habit.unit)

    db.session.commit()
    return jsonify(habit_to_dict(habit)), 200



# Alışkanlık Sil (DELETE)

@habits_bp.route("/habits/<int:habit_id>", methods=["DELETE"])
def delete_habit(habit_id):
    habit = Habit.query.get(habit_id)
    if not habit:
        return jsonify({"error": "Habit not found"}), 404

    db.session.delete(habit)
    db.session.commit()

    return jsonify({"message": "Habit deleted"}), 200

