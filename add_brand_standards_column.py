"""
Migration script to add 'standards' JSONB column to hotel_brands table.
Also adds tenant_id, is_active, and updated_at columns if missing.
"""
from sqlalchemy import create_engine, text
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv('nexus-buddy-backend/.env')

DATABASE_URL = os.getenv('DATABASE_URL', 'postgresql://postgres:ahinternational@localhost:5432/aiworkflow')

print(f"🔗 Connecting to database...")
print(f"   Database: {DATABASE_URL.split('@')[-1]}")

engine = create_engine(DATABASE_URL)

try:
    with engine.connect() as conn:
        print("\n📋 Starting migration for hotel_brands table...")
        
        # Add tenant_id column if not exists
        print("   ➤ Adding tenant_id column...")
        conn.execute(text("""
            DO $$ 
            BEGIN
                IF NOT EXISTS (
                    SELECT 1 FROM information_schema.columns 
                    WHERE table_name='hotel_brands' AND column_name='tenant_id'
                ) THEN
                    ALTER TABLE hotel_brands 
                    ADD COLUMN tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL;
                    RAISE NOTICE 'Added tenant_id column';
                END IF;
            END $$;
        """))
        
        # Add is_active column if not exists
        print("   ➤ Adding is_active column...")
        conn.execute(text("""
            DO $$ 
            BEGIN
                IF NOT EXISTS (
                    SELECT 1 FROM information_schema.columns 
                    WHERE table_name='hotel_brands' AND column_name='is_active'
                ) THEN
                    ALTER TABLE hotel_brands 
                    ADD COLUMN is_active BOOLEAN DEFAULT true;
                    RAISE NOTICE 'Added is_active column';
                END IF;
            END $$;
        """))
        
        # Add updated_at column if not exists
        print("   ➤ Adding updated_at column...")
        conn.execute(text("""
            DO $$ 
            BEGIN
                IF NOT EXISTS (
                    SELECT 1 FROM information_schema.columns 
                    WHERE table_name='hotel_brands' AND column_name='updated_at'
                ) THEN
                    ALTER TABLE hotel_brands 
                    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP;
                    RAISE NOTICE 'Added updated_at column';
                END IF;
            END $$;
        """))
        
        # Add standards JSONB column if not exists
        print("   ➤ Adding standards JSONB column...")
        conn.execute(text("""
            DO $$ 
            BEGIN
                IF NOT EXISTS (
                    SELECT 1 FROM information_schema.columns 
                    WHERE table_name='hotel_brands' AND column_name='standards'
                ) THEN
                    ALTER TABLE hotel_brands 
                    ADD COLUMN standards JSONB DEFAULT '{}'::jsonb;
                    RAISE NOTICE 'Added standards JSONB column';
                END IF;
            END $$;
        """))
        
        # Commit the transaction
        conn.commit()
        
        print("\n✅ Migration completed successfully!")
        print("\n📊 Column structure for hotel_brands:")
        
        # Show current columns
        result = conn.execute(text("""
            SELECT column_name, data_type, is_nullable
            FROM information_schema.columns
            WHERE table_name = 'hotel_brands'
            ORDER BY ordinal_position;
        """))
        
        print("\n   Columns:")
        for row in result:
            nullable = "NULL" if row[2] == "YES" else "NOT NULL"
            print(f"   • {row[0]:<20} {row[1]:<20} {nullable}")
        
        print("\n💡 Standards column structure:")
        print("""
   {
     "sheets": [
       {
         "area_name": "Kitchen",
         "area_code": "KITCHEN",
         "products": [
           {
             "product_name": "Stainless Steel Work Table",
             "model_no": "ST-2460",
             "specification": "24x60 inches, 18 gauge SS",
             "unit": "piece",
             "quantity_per_outlet": 3,
             "unit_price": 15000,
             "brand": "Ekco",
             "category": "Kitchen Equipment"
           }
         ]
       }
     ],
     "metadata": {
       "source_hotel": "Sample Hotel Name",
       "total_rooms": 150,
       "star_rating": 5,
       "last_updated": "2024-01-15"
     }
   }
        """)

except Exception as e:
    print(f"\n❌ Error during migration: {str(e)}")
    raise
finally:
    engine.dispose()
    print("\n🔌 Database connection closed")
