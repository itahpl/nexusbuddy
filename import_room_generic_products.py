"""
Import room generic products from CSV to database
Handles column name mapping and data transformation
"""

import pandas as pd
import psycopg2
from psycopg2.extras import execute_values
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Database connection
DB_CONFIG = {
    'dbname': os.getenv('DB_NAME', 'nexus_buddy'),
    'user': os.getenv('DB_USER', 'postgres'),
    'password': os.getenv('DB_PASSWORD', ''),
    'host': os.getenv('DB_HOST', 'localhost'),
    'port': os.getenv('DB_PORT', '5432')
}

# Column mapping: CSV column name -> Database column name
COLUMN_MAPPING = {
    '\ufeffid': 'id',  # Handle BOM character
    'id': 'id',
    'Generic Product Name': 'generic_product_name',
    'Category': 'category',
    'Sub Category': 'sub_category',
    'Determining Logic': 'determining_logic',
    'Qty Per Room': 'qty_per_room',
    'Par Level': 'par_level',
    'Sub Categorty 1': 'sub_categorty_1',
    
    # Tier columns
    'Select': 'select_tier',
    'Premium': 'premium_tier',
    'Luxury': 'luxury_tier',
    
    
    # IHG Brand columns
    'IHG | Holiday Inn Express': 'ihg_holiday_inn_express',
    'IHG | Holiday Inn': 'ihg_holiday_inn',
    'IHG | Vocco': 'ihg_vocco',
    'IHG | Crown Plaza': 'ihg_crown_plaza',
    
    # ACCOR Brand columns
    'ACCOR | Mercure /Grand Mercure': 'accor_mercure_grand_mercure',
    'ACCOR | Novotel': 'accor_novotel',
    
    # MARRIOTT Brand columns
    'MARRIOTT | FFI': 'marriott_ffi',
    'MARRIOTT | FBS': 'marriott_fbs',
    'MARRIOTT | CY': 'marriott_cy',
    'MARRIOTT | LM': 'marriott_lm',
    'MARRIOTT | MARRIOTT': 'marriott_marriott',
    'MARRIOTT | WESTIN': 'marriott_westin',
    'MARRIOTT | JW': 'marriott_jw',
    
    # HYATT Brand columns
    'HYATT | HYATT PLACE': 'hyatt_hyatt_place',
    'HYATT | HYATT CENTRIC': 'hyatt_hyatt_centric',
    'HYATT | HYATT REGENCY': 'hyatt_hyatt_regency',
    
    # HILTON Brand columns
    'HILTON | SPARK': 'hilton_spark',
    'HILTON | HAMPTON': 'hilton_hampton',
    'HILTON | HGI': 'hilton_hgi',
    'HILTON | DTH': 'hilton_dth',
    'HILTON | HILTON': 'hilton_hilton',
}


def clean_value(value):
    """Clean and standardize cell values"""
    if pd.isna(value):
        return None
    
    value_str = str(value).strip()
    
    # Handle empty strings
    if value_str == '' or value_str.lower() == 'nan':
        return None
    
    return value_str


def import_csv_to_database(csv_file_path):
    """Import CSV data into room_genric_products table"""
    
    print(f"Reading CSV file: {csv_file_path}")
    
    # Read CSV with UTF-8 BOM handling
    df = pd.read_csv(csv_file_path, encoding='utf-8-sig')
    
    print(f"Found {len(df)} rows in CSV")
    print(f"CSV columns: {list(df.columns)}")
    
    # Rename columns according to mapping
    df_renamed = df.rename(columns=COLUMN_MAPPING)
    
    print(f"Mapped columns: {list(df_renamed.columns)}")
    
    # Select only the columns that exist in the database
    db_columns = [
        'id', 'generic_product_name', 'category', 'sub_category', 
        'determining_logic', 'qty_per_room', 'par_level', 'sub_categorty_1',
        'select_tier', 'premium_tier', 'luxury_tier', 'service_apartment_tier',
        'ihg_holiday_inn_express', 'ihg_holiday_inn', 'ihg_vocco', 'ihg_crown_plaza',
        'accor_mercure_grand_mercure', 'accor_novotel',
        'marriott_ffi', 'marriott_fbs', 'marriott_cy', 'marriott_lm', 
        'marriott_marriott', 'marriott_westin', 'marriott_jw',
        'hyatt_hyatt_place', 'hyatt_hyatt_centric', 'hyatt_hyatt_regency',
        'hilton_spark', 'hilton_hampton', 'hilton_hgi', 'hilton_dth', 'hilton_hilton'
    ]
    
    # Filter to only existing columns
    available_columns = [col for col in db_columns if col in df_renamed.columns]
    df_final = df_renamed[available_columns]
    
    # Clean all values
    for col in df_final.columns:
        df_final[col] = df_final[col].apply(clean_value)
    
    print(f"Prepared {len(df_final)} rows for import")
    print(f"Columns to import: {available_columns}")
    
    # Connect to database
    print("Connecting to database...")
    conn = psycopg2.connect(**DB_CONFIG)
    cursor = conn.cursor()
    
    try:
        # Prepare insert statement
        columns_str = ', '.join(available_columns)
        placeholders = ', '.join(['%s'] * len(available_columns))
        
        insert_query = f"""
            INSERT INTO room_genric_products ({columns_str})
            VALUES %s
            ON CONFLICT (id) DO UPDATE SET
                {', '.join([f'{col} = EXCLUDED.{col}' for col in available_columns if col != 'id'])},
                updated_at = CURRENT_TIMESTAMP
        """
        
        # Convert dataframe to list of tuples
        values = [tuple(row) for row in df_final.values]
        
        print(f"Inserting {len(values)} rows...")
        execute_values(cursor, insert_query, values)
        
        conn.commit()
        print(f"✓ Successfully imported {len(values)} rows!")
        
        # Verify import
        cursor.execute("SELECT COUNT(*) FROM room_genric_products")
        count = cursor.fetchone()[0]
        print(f"✓ Total rows in table: {count}")
        
        # Show sample data
        cursor.execute("""
            SELECT id, generic_product_name, category, qty_per_room, par_level 
            FROM room_genric_products 
            LIMIT 5
        """)
        print("\nSample imported data:")
        for row in cursor.fetchall():
            print(f"  ID: {row[0]}, Product: {row[1]}, Category: {row[2]}")
            print(f"    Qty/Room: {row[3]}, Par Level: {row[4]}")
        
    except Exception as e:
        conn.rollback()
        print(f"✗ Error during import: {e}")
        raise
    
    finally:
        cursor.close()
        conn.close()
        print("Database connection closed")


def verify_import():
    """Verify the imported data"""
    conn = psycopg2.connect(**DB_CONFIG)
    cursor = conn.cursor()
    
    try:
        # Check total count
        cursor.execute("SELECT COUNT(*) FROM room_genric_products")
        total = cursor.fetchone()[0]
        print(f"\nTotal products: {total}")
        
        # Check by category
        cursor.execute("""
            SELECT category, COUNT(*) 
            FROM room_genric_products 
            WHERE category IS NOT NULL
            GROUP BY category 
            ORDER BY COUNT(*) DESC
        """)
        print("\nProducts by category:")
        for cat, count in cursor.fetchall():
            print(f"  {cat}: {count}")
        
        # Check tier distribution
        cursor.execute("""
            SELECT 
                SUM(CASE WHEN select_tier = 'Yes' THEN 1 ELSE 0 END) as select_count,
                SUM(CASE WHEN premium_tier = 'Yes' THEN 1 ELSE 0 END) as premium_count,
                SUM(CASE WHEN luxury_tier = 'Yes' THEN 1 ELSE 0 END) as luxury_count,
                SUM(CASE WHEN service_apartment_tier = 'Yes' THEN 1 ELSE 0 END) as service_apt_count
            FROM room_genric_products
        """)
        row = cursor.fetchone()
        print("\nTier distribution:")
        print(f"  Select: {row[0]}")
        print(f"  Premium: {row[1]}")
        print(f"  Luxury: {row[2]}")
        print(f"  Service Apartment: {row[3]}")
        
        # Check brand coverage (example: IHG)
        cursor.execute("""
            SELECT 
                SUM(CASE WHEN ihg_holiday_inn_express IS NOT NULL AND ihg_holiday_inn_express != '' THEN 1 ELSE 0 END) as hie,
                SUM(CASE WHEN ihg_holiday_inn IS NOT NULL AND ihg_holiday_inn != '' THEN 1 ELSE 0 END) as hi,
                SUM(CASE WHEN marriott_marriott IS NOT NULL AND marriott_marriott != '' THEN 1 ELSE 0 END) as marriott,
                SUM(CASE WHEN hyatt_hyatt_regency IS NOT NULL AND hyatt_hyatt_regency != '' THEN 1 ELSE 0 END) as hyatt
            FROM room_genric_products
        """)
        row = cursor.fetchone()
        print("\nBrand-specific products (sample):")
        print(f"  IHG Holiday Inn Express: {row[0]}")
        print(f"  IHG Holiday Inn: {row[1]}")
        print(f"  Marriott: {row[2]}")
        print(f"  Hyatt Regency: {row[3]}")
        
    finally:
        cursor.close()
        conn.close()


if __name__ == "__main__":
    import sys
    
    if len(sys.argv) < 2:
        print("Usage: python import_room_generic_products.py <csv_file_path>")
        print("\nExample:")
        print("  python import_room_generic_products.py room_generic_products.csv")
        sys.exit(1)
    
    csv_file = sys.argv[1]
    
    if not os.path.exists(csv_file):
        print(f"Error: File not found: {csv_file}")
        sys.exit(1)
    
    print("=" * 60)
    print("Room Generic Products CSV Import")
    print("=" * 60)
    
    import_csv_to_database(csv_file)
    
    print("\n" + "=" * 60)
    print("Verifying Import")
    print("=" * 60)
    
    verify_import()
    
    print("\n✓ Import complete!")
