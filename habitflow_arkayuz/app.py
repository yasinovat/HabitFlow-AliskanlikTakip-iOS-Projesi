from flask import Flask
from flask_cors import CORS
from db import db

from routes.habits import habits_bp
from routes.progress import progress_bp
from routes.stats import stats_bp


def create_app():
    app = Flask(__name__)
    CORS(app)

    # Veritabanı ayarları
    app.config["SQLALCHEMY_DATABASE_URI"] = "sqlite:///habitflow.db"
    app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False

    db.init_app(app)

    # Blueprint kayıtları
    app.register_blueprint(habits_bp)
    app.register_blueprint(progress_bp)
    app.register_blueprint(stats_bp)

    @app.route("/")
    def home():
        return "HabitFlow Arkayüz Çalışıyor!"

    with app.app_context():
        db.create_all()

    return app


if __name__ == "__main__":
    app = create_app()
    app.run(debug=True)

