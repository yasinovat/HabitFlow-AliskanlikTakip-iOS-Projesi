from flask import Blueprint, request, jsonify
from db import db
from models import Habit
from flask_jwt_extended import jwt_required, get_jwt_identity

habits_bp = Blueprint("habits", __name__)


# LIST
@habits_bp.route("/habits", methods=["GET"])
@jwt_required()
def list_habits():
    """
    Get All Habits for Current User
    ---
    tags:
      - Habits
    security:
      - Bearer: []
    responses:
      200:
        description: List of user's habits
        schema:
          type: array
          items:
            type: object
            properties:
              id:
                type: integer
              title:
                type: string
              description:
                type: string
              target_value:
                type: number
              unit:
                type: string
    """
    user_id = get_jwt_identity()
    habits = Habit.query.filter_by(user_id=user_id).all()

    return jsonify([
        {
            "id": h.id,
            "title": h.title,
            "description": h.description,
            "target_value": h.target_value,
            "unit": h.unit
        }
        for h in habits
    ]), 200


# CREATE
@habits_bp.route("/habits", methods=["POST"])
@jwt_required()
def add_habit():
    """
    Create New Habit
    ---
    tags:
      - Habits
    security:
      - Bearer: []
    parameters:
      - name: body
        in: body
        required: true
        schema:
          type: object
          required:
            - title
            - target_value
            - unit
          properties:
            title:
              type: string
              example: "Drink Water"
            description:
              type: string
              example: "Drink 8 glasses of water daily"
            target_value:
              type: number
              example: 8
            unit:
              type: string
              example: "glasses"
    responses:
      201:
        description: Habit created successfully
    """
    user_id = get_jwt_identity()
    data = request.json

    habit = Habit(
        user_id=user_id,
        title=data["title"],
        description=data.get("description"),
        target_value=data["target_value"],
        unit=data["unit"]
    )

    db.session.add(habit)
    db.session.commit()

    return jsonify({"message": "created"}), 201


# UPDATE
@habits_bp.route("/habits/<int:habit_id>", methods=["PUT"])
@jwt_required()
def update_habit(habit_id):
    """
    Update Existing Habit
    ---
    tags:
      - Habits
    security:
      - Bearer: []
    parameters:
      - name: habit_id
        in: path
        type: integer
        required: true
        description: ID of the habit to update
      - name: body
        in: body
        required: true
        schema:
          type: object
          properties:
            title:
              type: string
            description:
              type: string
            target_value:
              type: number
            unit:
              type: string
    responses:
      200:
        description: Habit updated successfully
      404:
        description: Habit not found
    """
    user_id = get_jwt_identity()
    habit = Habit.query.filter_by(id=habit_id, user_id=user_id).first()

    if not habit:
        return jsonify({"error": "habit not found"}), 404

    data = request.json
    habit.title = data.get("title", habit.title)
    habit.description = data.get("description", habit.description)
    habit.target_value = data.get("target_value", habit.target_value)
    habit.unit = data.get("unit", habit.unit)

    db.session.commit()

    return jsonify({"message": "updated"}), 200


# DELETE
@habits_bp.route("/habits/<int:habit_id>", methods=["DELETE"])
@jwt_required()
def delete_habit(habit_id):
    """
    Delete a Habit
    ---
    tags:
      - Habits
    security:
      - Bearer: []
    parameters:
      - name: habit_id
        in: path
        type: integer
        required: true
        description: ID of the habit to delete
    responses:
      200:
        description: Habit deleted successfully
      404:
        description: Habit not found
    """
    user_id = get_jwt_identity()
    habit = Habit.query.filter_by(id=habit_id, user_id=user_id).first()

    if not habit:
        return jsonify({"error": "habit not found"}), 404

    db.session.delete(habit)
    db.session.commit()

    return jsonify({"message": "deleted"}), 200





