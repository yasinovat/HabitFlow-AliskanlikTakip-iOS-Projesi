
from app import create_app
from db import db
from models import User, Category

def seed_database():
    app = create_app()
    
    with app.app_context():
        print("🌱 Seeding database...")
        
        # Check if admin already exists
        admin = User.query.filter_by(email="admin@habitflow.com").first()
        
        if not admin:
            # Create admin user
            admin = User(email="admin@habitflow.com", is_admin=True)
            admin.set_password("admin123")  # Change this password!
            db.session.add(admin)
            print("✅ Admin user created: admin@habitflow.com / admin123")
        else:
            print("ℹ️  Admin user already exists")
        
        # Create sample categories
        categories_data = [
            {"name": "Sağlık", "icon": "🏃", "color": "green"},
            {"name": "Eğitim", "icon": "📚", "color": "blue"},
            {"name": "Spor", "icon": "💪", "color": "red"},
            {"name": "Beslenme", "icon": "🥗", "color": "orange"},
            {"name": "Meditasyon", "icon": "🧘", "color": "purple"},
        ]
        
        for cat_data in categories_data:
            existing = Category.query.filter_by(name=cat_data["name"]).first()
            if not existing:
                category = Category(**cat_data)
                db.session.add(category)
                print(f"✅ Category created: {cat_data['name']}")
        
        db.session.commit()
        print("\n✨ Database seeding completed!")
        print("\n📝 Login credentials:")
        print("   Email: admin@habitflow.com")
        print("   Password: admin123")
        print("\n⚠️  IMPORTANT: Change the admin password after first login!")


if __name__ == "__main__":
    seed_database()
