import sys
import os
from dotenv import load_dotenv

# Load environment variables from backend
load_dotenv(os.path.join(os.path.dirname(__file__), 'nexus-buddy-backend', '.env'))

sys.path.insert(0, os.path.join(os.path.dirname(__file__), 'nexus-buddy-backend'))

from app.core.database import engine
from sqlalchemy import text

# Read the migration file
with open('migration_par_levels_final.sql', 'r', encoding='utf-8') as f:
    sql_content = f.read()

# Execute the migration
try:
    with engine.begin() as conn:
        # Execute as a single transaction
        conn.execute(text(sql_content))
        conn.commit()
    
    # Query results
    with engine.connect() as conn:
        result = conn.execute(text("""
            SELECT 
                (SELECT COUNT(*) FROM product_categories) as total_categories,
                (SELECT COUNT(*) FROM hotel_areas) as total_areas,
                (SELECT COUNT(*) FROM generic_products) as total_products,
                (SELECT COUNT(*) FROM par_levels) as total_par_levels
        """))
        row = result.fetchone()
        print(f"""
Migration completed successfully!
================================
Total Categories: {row[0]}
Total Areas: {row[1]}
Total Products: {row[2]}
Total PAR Levels: {row[3]}
================================
        """)
except Exception as e:
    print(f"Error during migration: {e}")
    sys.exit(1)
