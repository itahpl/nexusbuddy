"""Test Taj BOQ Generation"""
import asyncio
import sys
sys.path.append('D:/AI/nexus-buddy-backend')

from app.agents.brand_standards_agent import BrandStandardsBOQAgent
from app.agents.base_agent import AgentContext
from app.core.database import SessionLocal
from sqlalchemy import text
import json

async def test():
    db = SessionLocal()
    
    # First, find Taj brand_id
    print("🔍 Looking for Taj brand...")
    result = db.execute(text("""
        SELECT brand_id, brand_name, standards
        FROM hotel_brands
        WHERE LOWER(brand_name) LIKE '%taj%'
        LIMIT 1
    """)).fetchone()
    
    if not result:
        print("❌ Taj brand not found in database!")
        db.close()
        return
    
    brand_id = str(result[0])
    brand_name = result[1]
    standards = result[2]
    
    print(f"✅ Found brand: {brand_name} (ID: {brand_id})")
    
    if not standards:
        print("❌ No standards data found!")
        db.close()
        return
    
    # Check standards structure
    sheets = standards.get("sheets", [])
    print(f"📊 Standards has {len(sheets)} sheets:")
    for sheet in sheets[:3]:  # Show first 3
        sheet_name = sheet.get("sheet_name") or sheet.get("area_name", "Unknown")
        products = sheet.get("products", [])
        print(f"   - {sheet_name}: {len(products)} products")
    
    # Test BOQ generation
    print("\n🚀 Generating BOQ...")
    agent = BrandStandardsBOQAgent(db)
    context = AgentContext(tenant_id="00000000-0000-0000-0000-000000000000")
    
    result = await agent.execute(
        context,
        brand_id=brand_id,
        outlets={
            'rooms': 150,
            'kitchens': 2,
            'bars': 1,
            'restaurants': 1
        },
        export_excel=True
    )
    
    print(f"\n{'='*60}")
    print(f"Success: {result.success}")
    print(f"Message: {result.message}")
    print(f"{'='*60}")
    
    if result.data:
        sheets_data = result.data.get('sheets', [])
        print(f"\n📑 Generated {len(sheets_data)} BOQ sheets:")
        
        for sheet in sheets_data:
            sheet_name = sheet.get('sheet_name') or sheet.get('area_name', 'Unknown')
            products = sheet.get('products', [])
            subtotal = sheet.get('subtotal', 0)
            outlet_count = sheet.get('outlet_count', 0)
            
            print(f"\n  📄 {sheet_name}")
            print(f"     Outlets: {outlet_count}")
            print(f"     Products: {len(products)}")
            print(f"     Subtotal: ₹{subtotal:,.2f}")
            
            if products:
                print(f"     First 3 products:")
                for prod in products[:3]:
                    print(f"       • {prod.get('product_name')}: {prod.get('total_quantity')} @ ₹{prod.get('unit_price')} = ₹{prod.get('total_price'):,.2f}")
        
        # Summary
        summary = result.data.get('summary', {})
        print(f"\n💰 SUMMARY:")
        print(f"   Total Cost: ₹{summary.get('total_cost', 0):,.2f}")
        print(f"   Total Items: {summary.get('total_items', 0)}")
        print(f"   Total Sheets: {summary.get('total_sheets', 0)}")
        
        # Excel export
        excel_data = result.data.get('excel_export')
        if excel_data:
            print(f"\n📊 Excel Export:")
            print(f"   Filename: {excel_data.get('filename')}")
            print(f"   Base64 length: {len(excel_data.get('base64', ''))} chars")
        else:
            print("\n⚠️  No Excel export generated!")
    else:
        print("\n❌ No data in response!")
    
    db.close()

if __name__ == "__main__":
    asyncio.run(test())
