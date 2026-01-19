"""
Upload brand standards from JSON file to database.

Usage:
    python upload_brand_standards_json.py <brand_id> <json_file_path>
    
Example:
    python upload_brand_standards_json.py "123e4567-e89b-12d3-a456-426614174000" taj_standards.json
"""

import sys
import json
import os
from sqlalchemy import create_engine, text
from dotenv import load_dotenv

# Load environment variables
load_dotenv('nexus-buddy-backend/.env')

DATABASE_URL = os.getenv('DATABASE_URL', 'postgresql://postgres:ahinternational@localhost:5432/aiworkflow')

def load_json_file(file_path: str) -> dict:
    """Load JSON from file."""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            data = json.load(f)
        return data
    except FileNotFoundError:
        print(f"❌ Error: File not found: {file_path}")
        sys.exit(1)
    except json.JSONDecodeError as e:
        print(f"❌ Error: Invalid JSON in file: {e}")
        sys.exit(1)

def validate_standards_structure(standards: dict) -> bool:
    """Validate the standards JSON structure."""
    if not isinstance(standards, dict):
        print("❌ Error: Standards must be a JSON object")
        return False
    
    if 'sheets' not in standards:
        print("❌ Error: Standards must have 'sheets' array")
        return False
    
    if not isinstance(standards['sheets'], list):
        print("❌ Error: 'sheets' must be an array")
        return False
    
    # Validate each sheet
    for i, sheet in enumerate(standards['sheets']):
        if 'area_name' not in sheet:
            print(f"❌ Error: Sheet {i+1} missing 'area_name'")
            return False
        
        if 'products' not in sheet:
            print(f"❌ Error: Sheet {i+1} ('{sheet['area_name']}') missing 'products' array")
            return False
        
        if not isinstance(sheet['products'], list):
            print(f"❌ Error: Sheet {i+1} ('{sheet['area_name']}') 'products' must be an array")
            return False
        
        # Validate products
        for j, product in enumerate(sheet['products']):
            required_fields = ['product_name', 'quantity_per_outlet', 'unit_price']
            for field in required_fields:
                if field not in product:
                    print(f"❌ Error: Sheet '{sheet['area_name']}', Product {j+1} missing '{field}'")
                    return False
    
    return True

def upload_standards(brand_id: str, standards: dict) -> bool:
    """Upload standards to database."""
    
    print(f"🔗 Connecting to database...")
    engine = create_engine(DATABASE_URL)
    
    try:
        with engine.connect() as conn:
            # Check if brand exists
            result = conn.execute(
                text("SELECT brand_name, brand_category FROM hotel_brands WHERE brand_id = :brand_id"),
                {"brand_id": brand_id}
            ).fetchone()
            
            if not result:
                print(f"❌ Error: Brand with ID '{brand_id}' not found")
                return False
            
            brand_name = result[0]
            brand_category = result[1]
            
            print(f"📋 Found brand: {brand_name} ({brand_category})")
            
            # Update standards
            conn.execute(
                text("""
                    UPDATE hotel_brands 
                    SET standards = :standards::jsonb,
                        updated_at = CURRENT_TIMESTAMP
                    WHERE brand_id = :brand_id
                """),
                {
                    "brand_id": brand_id,
                    "standards": json.dumps(standards)
                }
            )
            
            conn.commit()
            
            # Calculate statistics
            total_sheets = len(standards.get('sheets', []))
            total_products = sum(len(sheet.get('products', [])) for sheet in standards.get('sheets', []))
            
            print(f"\n✅ Success! Uploaded standards for '{brand_name}'")
            print(f"   📊 Statistics:")
            print(f"      • Total sheets: {total_sheets}")
            print(f"      • Total products: {total_products}")
            
            # Show sheet breakdown
            print(f"\n   📑 Sheets uploaded:")
            for sheet in standards.get('sheets', []):
                area_name = sheet.get('area_name')
                product_count = len(sheet.get('products', []))
                print(f"      • {area_name}: {product_count} products")
            
            # Show metadata if present
            metadata = standards.get('metadata', {})
            if metadata:
                print(f"\n   📝 Metadata:")
                for key, value in metadata.items():
                    print(f"      • {key}: {value}")
            
            return True
            
    except Exception as e:
        print(f"❌ Database error: {str(e)}")
        return False
    finally:
        engine.dispose()

def list_brands():
    """List all brands to help find brand_id."""
    
    print("📋 Available brands:\n")
    engine = create_engine(DATABASE_URL)
    
    try:
        with engine.connect() as conn:
            result = conn.execute(text("""
                SELECT 
                    b.brand_id,
                    b.brand_name,
                    b.brand_category,
                    c.chain_name,
                    CASE 
                        WHEN b.standards IS NOT NULL AND b.standards != '{}'::jsonb 
                        THEN true 
                        ELSE false 
                    END as has_standards
                FROM hotel_brands b
                LEFT JOIN hotel_chains c ON b.chain_id = c.chain_id
                WHERE b.is_active = true
                ORDER BY c.chain_name, b.brand_name
            """)).fetchall()
            
            if not result:
                print("❌ No brands found. Please import hotel chains and brands first.")
                return
            
            for row in result:
                brand_id = row[0]
                brand_name = row[1]
                brand_category = row[2] or 'N/A'
                chain_name = row[3] or 'Independent'
                has_standards = row[4]
                
                status = "✓" if has_standards else "○"
                print(f"{status} {brand_name:<30} ({brand_category:<10}) - {chain_name}")
                print(f"   Brand ID: {brand_id}")
                print()
    
    finally:
        engine.dispose()

def create_sample_json_template(output_file: str = "brand_standards_template.json"):
    """Create a sample JSON template file."""
    
    template = {
        "sheets": [
            {
                "area_name": "Guest Room",
                "area_code": "GUEST_ROOM",
                "room_type": "Deluxe King",
                "products": [
                    {
                        "product_name": "Bed Sheet Set",
                        "model_no": "BS-K-300TC",
                        "specification": "300 Thread Count, Egyptian Cotton, White, King Size",
                        "unit": "set",
                        "quantity_per_outlet": 3,
                        "unit_price": 2500,
                        "brand": "Welspun",
                        "category": "Linen"
                    },
                    {
                        "product_name": "Bath Towel",
                        "model_no": "BT-600GSM",
                        "specification": "600 GSM, 100% Cotton, White, 30x60 inches",
                        "unit": "piece",
                        "quantity_per_outlet": 6,
                        "unit_price": 450,
                        "brand": "Trident",
                        "category": "Linen"
                    }
                ]
            },
            {
                "area_name": "Kitchen",
                "area_code": "KITCHEN",
                "products": [
                    {
                        "product_name": "Stainless Steel Work Table",
                        "model_no": "ST-WT-2460",
                        "specification": "24x60 inches, 18 Gauge SS304",
                        "unit": "piece",
                        "quantity_per_outlet": 5,
                        "unit_price": 18000,
                        "brand": "Ekco",
                        "category": "Kitchen Equipment"
                    }
                ]
            },
            {
                "area_name": "Bar",
                "area_code": "BAR",
                "products": [
                    {
                        "product_name": "Bar Counter with Sink",
                        "model_no": "BC-SS-8FT",
                        "specification": "8 Feet, SS Top, Built-in Sink",
                        "unit": "piece",
                        "quantity_per_outlet": 1,
                        "unit_price": 150000,
                        "brand": "Custom",
                        "category": "Bar Furniture"
                    }
                ]
            }
        ],
        "metadata": {
            "source_hotel": "Sample Hotel Name",
            "total_rooms": 150,
            "star_rating": 5,
            "property_type": "luxury",
            "city": "Mumbai",
            "last_updated": "2024-12-27",
            "extracted_by": "Your Name",
            "notes": "Extracted from historical BOQ"
        }
    }
    
    with open(output_file, 'w', encoding='utf-8') as f:
        json.dump(template, f, indent=2, ensure_ascii=False)
    
    print(f"✅ Created sample template: {output_file}")
    print(f"\n💡 Edit this file with your actual BOQ data, then upload using:")
    print(f"   python upload_brand_standards_json.py <brand_id> {output_file}")

def main():
    print("=" * 80)
    print("Brand Standards JSON Upload Tool")
    print("=" * 80)
    print()
    
    if len(sys.argv) == 1:
        print("Usage:")
        print("  1. List all brands:")
        print("     python upload_brand_standards_json.py --list")
        print()
        print("  2. Create sample template:")
        print("     python upload_brand_standards_json.py --template")
        print()
        print("  3. Upload standards:")
        print("     python upload_brand_standards_json.py <brand_id> <json_file>")
        print()
        print("Examples:")
        print("  python upload_brand_standards_json.py --list")
        print("  python upload_brand_standards_json.py --template")
        print("  python upload_brand_standards_json.py \"123e4567-e89b-12d3-a456-426614174000\" taj_standards.json")
        sys.exit(0)
    
    # Handle commands
    if sys.argv[1] == '--list':
        list_brands()
        sys.exit(0)
    
    if sys.argv[1] == '--template':
        output_file = sys.argv[2] if len(sys.argv) > 2 else "brand_standards_template.json"
        create_sample_json_template(output_file)
        sys.exit(0)
    
    # Upload mode
    if len(sys.argv) < 3:
        print("❌ Error: Please provide both brand_id and json_file")
        print("   Usage: python upload_brand_standards_json.py <brand_id> <json_file>")
        sys.exit(1)
    
    brand_id = sys.argv[1]
    json_file = sys.argv[2]
    
    print(f"📂 Loading JSON from: {json_file}")
    standards = load_json_file(json_file)
    
    print(f"✓ JSON loaded successfully")
    print()
    
    print(f"🔍 Validating structure...")
    if not validate_standards_structure(standards):
        sys.exit(1)
    
    print(f"✓ Structure valid")
    print()
    
    # Show preview
    total_sheets = len(standards.get('sheets', []))
    total_products = sum(len(sheet.get('products', [])) for sheet in standards.get('sheets', []))
    print(f"📊 Preview:")
    print(f"   • Total sheets: {total_sheets}")
    print(f"   • Total products: {total_products}")
    print()
    
    # Upload
    success = upload_standards(brand_id, standards)
    
    if success:
        print(f"\n🎉 Brand standards uploaded successfully!")
        print(f"\n💡 You can now generate BOQ using:")
        print(f"   Chat: 'Generate BOQ for this brand with 150 rooms, 2 kitchens'")
        print(f"   API: POST /api/v1/ai/chat")
    else:
        print(f"\n❌ Upload failed")
        sys.exit(1)

if __name__ == "__main__":
    main()
