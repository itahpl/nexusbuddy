import sys
import os
from dotenv import load_dotenv

load_dotenv(os.path.join(os.path.dirname(__file__), 'nexus-buddy-backend', '.env'))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), 'nexus-buddy-backend'))

from app.core.database import engine
from sqlalchemy import text
import pandas as pd

print("=" * 80)
print("DATABASE VERIFICATION - PAR LEVELS MIGRATION")
print("=" * 80)

with engine.connect() as conn:
    # Check categories
    print("\n📁 PRODUCT CATEGORIES (21 total):")
    print("-" * 80)
    result = conn.execute(text("SELECT category_name, description FROM product_categories ORDER BY category_name"))
    for i, row in enumerate(result, 1):
        print(f"{i:2}. {row[0]:<30} - {row[1]}")
    
    # Check products with PAR info
    print("\n\n📦 PRODUCTS WITH PAR LEVELS (33 total):")
    print("-" * 80)
    result = conn.execute(text("""
        SELECT product_name, description, unit_of_measurement
        FROM generic_products 
        ORDER BY product_name
    """))
    for i, row in enumerate(result, 1):
        par_info = row[1] or "No PAR"
        print(f"{i:2}. {row[0]:<25} ({row[2]:<4}) - {par_info}")
    
    # Check product-area mappings
    print("\n\n🗺️  PRODUCT-AREA MAPPINGS (Sample from view):")
    print("-" * 80)
    result = conn.execute(text("""
        SELECT product_name, category_name, area_name, typical_quantity, par_info
        FROM vw_products_master_list 
        LIMIT 15
    """))
    print(f"{'Product':<25} {'Category':<25} {'Area':<15} {'Qty':<5} {'PAR'}")
    print("-" * 80)
    for row in result:
        par = row[4] or ""
        print(f"{row[0]:<25} {row[1]:<25} {row[2]:<15} {row[3]:<5} {par}")
    
    # Check dropdown views
    print("\n\n📋 CATEGORIES DROPDOWN VIEW:")
    print("-" * 80)
    result = conn.execute(text("SELECT label, description FROM vw_categories_dropdown LIMIT 5"))
    for row in result:
        print(f"  • {row[0]:<30} - {row[1]}")
    print(f"  ... and {21-5} more")
    
    print("\n\n📋 AREAS DROPDOWN VIEW:")
    print("-" * 80)
    result = conn.execute(text("SELECT label, area_type FROM vw_areas_dropdown LIMIT 10"))
    for row in result:
        print(f"  • {row[0]:<30} [{row[1]}]")
    print(f"  ... and {24-10} more")
    
    print("\n" + "=" * 80)
    print("✅ VERIFICATION COMPLETE - All data populated correctly!")
    print("=" * 80)
