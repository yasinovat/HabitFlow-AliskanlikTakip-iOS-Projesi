from flask import Blueprint, jsonify
from db import db
from models import Notification
from flask_jwt_extended import jwt_required, get_jwt_identity

notifications_bp = Blueprint("notifications", __name__, url_prefix="/notifications")


@notifications_bp.route("/", methods=["GET"])
@jwt_required()
def get_notifications():
    """
    Get User's Notifications
    ---
    tags:
      - Notifications
    security:
      - Bearer: []
    responses:
      200:
        description: List of user notifications
        schema:
          type: array
          items:
            type: object
            properties:
              id:
                type: integer
              title:
                type: string
              message:
                type: string
              is_read:
                type: boolean
              created_at:
                type: string
    """
    user_id = get_jwt_identity()
    notifications = Notification.query.filter_by(user_id=user_id).order_by(
        Notification.created_at.desc()
    ).all()
    
    return jsonify([
        {
            "id": n.id,
            "title": n.title,
            "message": n.message,
            "is_read": n.is_read,
            "created_at": n.created_at.isoformat() if n.created_at else None
        }
        for n in notifications
    ]), 200


@notifications_bp.route("/unread-count", methods=["GET"])
@jwt_required()
def get_unread_count():
    """
    Get Unread Notifications Count
    ---
    tags:
      - Notifications
    security:
      - Bearer: []
    responses:
      200:
        description: Count of unread notifications
        schema:
          type: object
          properties:
            unread_count:
              type: integer
    """
    user_id = get_jwt_identity()
    count = Notification.query.filter_by(user_id=user_id, is_read=False).count()
    
    return jsonify({"unread_count": count}), 200


@notifications_bp.route("/<int:notification_id>/read", methods=["PUT"])
@jwt_required()
def mark_as_read(notification_id):
    """
    Mark Notification as Read
    ---
    tags:
      - Notifications
    security:
      - Bearer: []
    parameters:
      - name: notification_id
        in: path
        type: integer
        required: true
        description: ID of the notification
    responses:
      200:
        description: Notification marked as read
      404:
        description: Notification not found
    """
    user_id = get_jwt_identity()
    notification = Notification.query.filter_by(
        id=notification_id,
        user_id=user_id
    ).first()
    
    if not notification:
        return jsonify({"error": "Notification not found"}), 404
    
    notification.is_read = True
    db.session.commit()
    
    return jsonify({"message": "Marked as read"}), 200


@notifications_bp.route("/mark-all-read", methods=["PUT"])
@jwt_required()
def mark_all_read():
    """
    Mark All Notifications as Read
    ---
    tags:
      - Notifications
    security:
      - Bearer: []
    responses:
      200:
        description: All notifications marked as read
    """
    user_id = get_jwt_identity()
    Notification.query.filter_by(user_id=user_id, is_read=False).update(
        {"is_read": True}
    )
    db.session.commit()
    
    return jsonify({"message": "All marked as read"}), 200


@notifications_bp.route("/<int:notification_id>", methods=["DELETE"])
@jwt_required()
def delete_notification(notification_id):
    """
    Delete Notification
    ---
    tags:
      - Notifications
    security:
      - Bearer: []
    parameters:
      - name: notification_id
        in: path
        type: integer
        required: true
        description: ID of the notification to delete
    responses:
      200:
        description: Notification deleted successfully
      404:
        description: Notification not found
    """
    user_id = get_jwt_identity()
    notification = Notification.query.filter_by(
        id=notification_id,
        user_id=user_id
    ).first()
    
    if not notification:
        return jsonify({"error": "Notification not found"}), 404
    
    db.session.delete(notification)
    db.session.commit()
    
    return jsonify({"message": "Notification deleted"}), 200
