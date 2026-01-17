from flask import Blueprint, request, jsonify
from db import db
from models import User, Habit, Notification, Category
from flask_jwt_extended import jwt_required, get_jwt_identity
from functools import wraps

admin_bp = Blueprint("admin", __name__, url_prefix="/admin")


# Admin decorator
def admin_required(fn):
    @wraps(fn)
    @jwt_required()
    def wrapper(*args, **kwargs):
        user_id = get_jwt_identity()
        user = User.query.get(user_id)
        
        if not user or not user.is_admin:
            return jsonify({"error": "Admin access required"}), 403
        
        return fn(*args, **kwargs)
    return wrapper


# GET ALL USERS
@admin_bp.route("/users", methods=["GET"])
@admin_required
def get_all_users():
    """
    Get All Users (Admin Only)
    ---
    tags:
      - Admin
    security:
      - Bearer: []
    responses:
      200:
        description: List of all users
        schema:
          type: array
          items:
            type: object
            properties:
              id:
                type: integer
              email:
                type: string
              is_admin:
                type: boolean
              created_at:
                type: string
              habits_count:
                type: integer
      403:
        description: Admin access required
    """
    users = User.query.all()
    
    return jsonify([
        {
            "id": u.id,
            "email": u.email,
            "is_admin": u.is_admin,
            "created_at": u.created_at.isoformat() if u.created_at else None,
            "habits_count": len(u.habits)
        }
        for u in users
    ]), 200


# GET SYSTEM STATISTICS
@admin_bp.route("/stats", methods=["GET"])
@admin_required
def get_system_stats():
    """
    Get System Statistics (Admin Only)
    ---
    tags:
      - Admin
    security:
      - Bearer: []
    responses:
      200:
        description: System statistics
        schema:
          type: object
          properties:
            total_users:
              type: integer
            total_habits:
              type: integer
            total_categories:
              type: integer
            total_notifications:
              type: integer
            unread_notifications:
              type: integer
      403:
        description: Admin access required
    """
    total_users = User.query.count()
    total_habits = Habit.query.count()
    total_categories = Category.query.count()
    total_notifications = Notification.query.count()
    unread_notifications = Notification.query.filter_by(is_read=False).count()
    
    return jsonify({
        "total_users": total_users,
        "total_habits": total_habits,
        "total_categories": total_categories,
        "total_notifications": total_notifications,
        "unread_notifications": unread_notifications
    }), 200


# SEND NOTIFICATION TO USER(S)
@admin_bp.route("/notifications/send", methods=["POST"])
@admin_required
def send_notification():
    """
    Send Notification to User(s) (Admin Only)
    ---
    tags:
      - Admin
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
            - message
          properties:
            title:
              type: string
              example: "Important Update"
            message:
              type: string
              example: "System maintenance scheduled"
            user_id:
              type: integer
              description: Optional - send to specific user, omit to send to all
    responses:
      201:
        description: Notification sent successfully
      400:
        description: Missing required fields
      403:
        description: Admin access required
      404:
        description: User not found
    """
    data = request.json
    title = data.get("title")
    message = data.get("message")
    user_id = data.get("user_id")  # Optional
    
    if not title or not message:
        return jsonify({"error": "Title and message required"}), 400
    
    if user_id:
        # Send to specific user
        user = User.query.get(user_id)
        if not user:
            return jsonify({"error": "User not found"}), 404
        
        notification = Notification(
            user_id=user_id,
            title=title,
            message=message
        )
        db.session.add(notification)
        db.session.commit()
        
        return jsonify({"message": "Notification sent to user"}), 201
    else:
        # Send to all users
        users = User.query.all()
        for user in users:
            notification = Notification(
                user_id=user.id,
                title=title,
                message=message
            )
            db.session.add(notification)
        
        db.session.commit()
        return jsonify({"message": f"Notification sent to {len(users)} users"}), 201


# MANAGE CATEGORIES
@admin_bp.route("/categories", methods=["GET"])
@admin_required
def get_categories():
    """
    Get All Categories (Admin Only)
    ---
    tags:
      - Admin
    security:
      - Bearer: []
    responses:
      200:
        description: List of all categories
        schema:
          type: array
          items:
            type: object
            properties:
              id:
                type: integer
              name:
                type: string
              icon:
                type: string
              color:
                type: string
              habits_count:
                type: integer
      403:
        description: Admin access required
    """
    categories = Category.query.all()
    
    return jsonify([
        {
            "id": c.id,
            "name": c.name,
            "icon": c.icon,
            "color": c.color,
            "habits_count": len(c.habits)
        }
        for c in categories
    ]), 200


@admin_bp.route("/categories", methods=["POST"])
@admin_required
def create_category():
    """
    Create New Category (Admin Only)
    ---
    tags:
      - Admin
    security:
      - Bearer: []
    parameters:
      - name: body
        in: body
        required: true
        schema:
          type: object
          required:
            - name
          properties:
            name:
              type: string
              example: "Health"
            icon:
              type: string
              example: "💪"
            color:
              type: string
              example: "#FF5733"
    responses:
      201:
        description: Category created successfully
      400:
        description: Missing name or category already exists
      403:
        description: Admin access required
    """
    data = request.json
    name = data.get("name")
    
    if not name:
        return jsonify({"error": "Category name required"}), 400
    
    if Category.query.filter_by(name=name).first():
        return jsonify({"error": "Category already exists"}), 400
    
    category = Category(
        name=name,
        icon=data.get("icon"),
        color=data.get("color")
    )
    
    db.session.add(category)
    db.session.commit()
    
    return jsonify({
        "message": "Category created",
        "id": category.id
    }), 201


@admin_bp.route("/categories/<int:category_id>", methods=["DELETE"])
@admin_required
def delete_category(category_id):
    """
    Delete Category (Admin Only)
    ---
    tags:
      - Admin
    security:
      - Bearer: []
    parameters:
      - name: category_id
        in: path
        type: integer
        required: true
        description: ID of the category to delete
    responses:
      200:
        description: Category deleted successfully
      403:
        description: Admin access required
      404:
        description: Category not found
    """
    category = Category.query.get(category_id)
    
    if not category:
        return jsonify({"error": "Category not found"}), 404
    
    db.session.delete(category)
    db.session.commit()
    
    return jsonify({"message": "Category deleted"}), 200
