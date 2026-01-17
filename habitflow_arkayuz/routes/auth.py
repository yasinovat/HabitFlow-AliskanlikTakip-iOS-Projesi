from flask import Blueprint, request, jsonify
from db import db
from models import User, PasswordResetToken
from flask_jwt_extended import create_access_token
from datetime import timedelta, datetime
import uuid

auth_bp = Blueprint("auth", __name__)

@auth_bp.route("/register", methods=["POST"])
def register():
    """
    User Registration
    ---
    tags:
      - Authentication
    parameters:
      - name: body
        in: body
        required: true
        schema:
          type: object
          required:
            - email
            - password
          properties:
            email:
              type: string
              example: user@example.com
            password:
              type: string
              example: password123
    responses:
      201:
        description: User successfully created
      400:
        description: Email already exists
    """
    data = request.json
    email = data.get("email")
    password = data.get("password")

    if User.query.filter_by(email=email).first():
        return jsonify({"error": "Email already exists"}), 400

    user = User(email=email)
    user.set_password(password)

    db.session.add(user)
    db.session.commit()

    return jsonify({"message": "User created"}), 201



@auth_bp.route("/login", methods=["POST"])
def login():
    """
    User Login
    ---
    tags:
      - Authentication
    parameters:
      - name: body
        in: body
        required: true
        schema:
          type: object
          required:
            - email
            - password
          properties:
            email:
              type: string
              example: user@example.com
            password:
              type: string
              example: password123
    responses:
      200:
        description: Login successful, returns JWT token
        schema:
          type: object
          properties:
            token:
              type: string
            user:
              type: object
              properties:
                id:
                  type: integer
                email:
                  type: string
                is_admin:
                  type: boolean
      401:
        description: Invalid credentials
    """
    data = request.json
    email = data.get("email")
    password = data.get("password")

    user = User.query.filter_by(email=email).first()

    if not user or not user.check_password(password):
        return jsonify({"error": "Invalid credentials"}), 401

    token = create_access_token(
        identity=str(user.id),
        expires_delta=timedelta(days=7)
    )

    return jsonify({
        "token": token,
        "user": {
            "id": user.id,
            "email": user.email,
            "is_admin": user.is_admin
        }
    }), 200


@auth_bp.route("/forgot-password", methods=["POST"])
def forgot_password():
    """
    Request Password Reset
    ---
    tags:
      - Authentication
    parameters:
      - name: body
        in: body
        required: true
        schema:
          type: object
          required:
            - email
          properties:
            email:
              type: string
              example: user@example.com
    responses:
      200:
        description: Password reset token generated
      404:
        description: Email not found
    """
    data = request.json
    email = data.get("email")
    
    user = User.query.filter_by(email=email).first()
    
    if not user:
        return jsonify({"error": "Email not found"}), 404
    
    # Generate unique token
    reset_token = str(uuid.uuid4())
    expires_at = datetime.utcnow() + timedelta(hours=1)
    
    # Save token to database
    token_entry = PasswordResetToken(
        user_id=user.id,
        token=reset_token,
        expires_at=expires_at
    )
    
    db.session.add(token_entry)
    db.session.commit()
    
    
    print(f"\n{'='*50}")
    print(f"PASSWORD RESET TOKEN for {email}:")
    print(f"Token: {reset_token}")
    print(f"Expires at: {expires_at}")
    print(f"{'='*50}\n")
    
    return jsonify({
        "message": "Password reset token generated",
        "token": reset_token,  # Remove this in production!
        "expires_in_minutes": 60
    }), 200


@auth_bp.route("/reset-password", methods=["POST"])
def reset_password():
    """
    Reset Password with Token
    ---
    tags:
      - Authentication
    parameters:
      - name: body
        in: body
        required: true
        schema:
          type: object
          required:
            - token
            - new_password
          properties:
            token:
              type: string
              example: "uuid-token-here"
            new_password:
              type: string
              example: newpassword123
    responses:
      200:
        description: Password reset successful
      400:
        description: Invalid or expired token
    """
    data = request.json
    token = data.get("token")
    new_password = data.get("new_password")
    
    if not token or not new_password:
        return jsonify({"error": "Token and new password required"}), 400
    
    # Find token in database
    token_entry = PasswordResetToken.query.filter_by(token=token, used=False).first()
    
    if not token_entry:
        return jsonify({"error": "Invalid token"}), 400
    
    # Check if token expired
    if datetime.utcnow() > token_entry.expires_at:
        return jsonify({"error": "Token expired"}), 400
    
    # Update user password
    user = User.query.get(token_entry.user_id)
    user.set_password(new_password)
    
    # Mark token as used
    token_entry.used = True
    
    db.session.commit()
    
    return jsonify({"message": "Password reset successful"}), 200

