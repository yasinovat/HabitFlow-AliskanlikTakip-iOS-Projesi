from datetime import datetime
from db import db

class Habit(db.Model):
    __tablename__ = "habits"

    id = db.Column(db.Integer, primary_key=True)
    title = db.Column(db.String(120), nullable=False)
    description = db.Column(db.String(255))
    target_value = db.Column(db.Integer, nullable=False)
    unit = db.Column(db.String(50), nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

    progresses = db.relationship(
        "HabitProgress",
        backref="habit",
        lazy=True,
        cascade="all, delete-orphan"
    )


class HabitProgress(db.Model):
    __tablename__ = "habit_progress"

    id = db.Column(db.Integer, primary_key=True)
    habit_id = db.Column(db.Integer, db.ForeignKey("habits.id"), nullable=False)
    date = db.Column(db.String(10), nullable=False)
    is_completed = db.Column(db.Boolean, default=False)
    progress_value = db.Column(db.Integer, default=0)

    def to_dict(self):
        return {
            "id": self.id,
            "habit_id": self.habit_id,
            "date": self.date,
            "progress_value": self.progress_value,
            "is_completed": self.is_completed,
            "target_value": self.habit.target_value,   
            "unit": self.habit.unit                    
        }


def habit_to_dict(habit: Habit):
    return {
        "id": habit.id,
        "title": habit.title,
        "description": habit.description,
        "target_value": habit.target_value,
        "unit": habit.unit,
        "created_at": habit.created_at.isoformat() if habit.created_at else None,
    }
