import sys
import os
from dotenv import load_dotenv

load_dotenv(os.path.join(os.path.dirname(__file__), 'nexus-buddy-backend', '.env'))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), 'nexus-buddy-backend'))

from app.core.database import engine
from sqlalchemy import inspect

inspector = inspect(engine)
tables = ['product_categories', 'hotel_areas', 'generic_products', 'par_levels']

for table in tables:
    print(f"\n{table}:")
    for col in inspector.get_columns(table):
        print(f"  {col['name']}: {col['type']}")
