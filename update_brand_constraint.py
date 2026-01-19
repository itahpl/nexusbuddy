"""
Update hotel_brands table constraint to accept more categories
"""
from sqlalchemy import create_engine, text

# Database connection - using same credentials as backend
DATABASE_URL = "postgresql://postgres:Password123@localhost:5432/nexus_buddy_db"

try:
    engine = create_engine(DATABASE_URL)
    
    with engine.connect() as conn:
        print("Dropping old constraint...")
        conn.execute(text("""
            ALTER TABLE hotel_brands 
            DROP CONSTRAINT IF EXISTS hotel_brands_brand_category_check
        """))
        
        print("Adding new constraint with 'select' category...")
        conn.execute(text("""
            ALTER TABLE hotel_brands 
            ADD CONSTRAINT hotel_brands_brand_category_check 
            CHECK (brand_category IN ('luxury', 'premium', 'mid-range', 'budget', 'boutique', 'select'))
        """))
        
        conn.commit()
        
    print("✅ Success! Constraint updated.")
    print("Valid categories now: luxury, premium, mid-range, budget, boutique, select")
    print("\nNow you can import CSV with 'Select' category (case-insensitive)")
    
except Exception as e:
    print(f"❌ Error: {e}")
    print("\nTip: Check your database password in nexus-buddy-backend/.env file")

