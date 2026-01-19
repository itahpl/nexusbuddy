"""
Validate and preview brand standards JSON file.

Usage:
    python validate_brand_json.py <json_file>
"""

import sys
import json
from typing import Dict, Any

def load_and_validate(file_path: str):
    """Load and validate JSON file."""
    
    print("=" * 80)
    print("Brand Standards JSON Validator & Preview")
    print("=" * 80)
    print()
    
    # Load file
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            data = json.load(f)
        print(f"✅ JSON loaded successfully from: {file_path}\n")
    except FileNotFoundError:
        print(f"❌ Error: File not found: {file_path}")
        sys.exit(1)
    except json.JSONDecodeError as e:
        print(f"❌ Error: Invalid JSON syntax")
        print(f"   {str(e)}")
        sys.exit(1)
    
    # Validate structure
    errors = []
    warnings = []
    
    if not isinstance(data, dict):
        errors.append("Root must be a JSON object")
    
    if 'sheets' not in data:
        errors.append("Missing required field: 'sheets'")
    elif not isinstance(data['sheets'], list):
        errors.append("'sheets' must be an array")
    else:
        # Validate sheets
        if len(data['sheets']) == 0:
            warnings.append("No sheets found")
        
        for i, sheet in enumerate(data['sheets']):
            sheet_num = i + 1
            
            if 'area_name' not in sheet:
                errors.append(f"Sheet {sheet_num}: Missing 'area_name'")
            
            if 'products' not in sheet:
                errors.append(f"Sheet {sheet_num}: Missing 'products' array")
            elif not isinstance(sheet['products'], list):
                errors.append(f"Sheet {sheet_num}: 'products' must be an array")
            else:
                if len(sheet['products']) == 0:
                    warnings.append(f"Sheet {sheet_num} ({sheet.get('area_name', 'Unknown')}): No products")
                
                # Validate products
                for j, product in enumerate(sheet['products']):
                    prod_num = j + 1
                    
                    if 'product_name' not in product:
                        errors.append(f"Sheet {sheet_num}, Product {prod_num}: Missing 'product_name'")
                    
                    if 'quantity_per_outlet' not in product:
                        errors.append(f"Sheet {sheet_num}, Product {prod_num}: Missing 'quantity_per_outlet'")
                    elif not isinstance(product['quantity_per_outlet'], (int, float)):
                        errors.append(f"Sheet {sheet_num}, Product {prod_num}: 'quantity_per_outlet' must be a number")
                    
                    if 'unit_price' not in product:
                        errors.append(f"Sheet {sheet_num}, Product {prod_num}: Missing 'unit_price'")
                    elif not isinstance(product['unit_price'], (int, float)):
                        errors.append(f"Sheet {sheet_num}, Product {prod_num}: 'unit_price' must be a number")
                    
                    # Optional field warnings
                    if 'unit' not in product:
                        warnings.append(f"Sheet {sheet_num}, Product {prod_num} ({product.get('product_name', 'Unknown')}): Missing 'unit' (will default to 'piece')")
    
    if 'metadata' not in data:
        warnings.append("Missing 'metadata' section (recommended)")
    elif isinstance(data['metadata'], dict):
        meta = data['metadata']
        if 'source_hotel' not in meta or meta.get('source_hotel') == 'TO_BE_UPDATED':
            warnings.append("Metadata: 'source_hotel' should be updated")
        if 'total_rooms' not in meta or meta.get('total_rooms') == 0:
            warnings.append("Metadata: 'total_rooms' should be updated")
    
    # Print results
    if errors:
        print("❌ VALIDATION ERRORS:\n")
        for error in errors:
            print(f"   • {error}")
        print()
        sys.exit(1)
    
    print("✅ VALIDATION PASSED\n")
    
    if warnings:
        print("⚠️  WARNINGS:\n")
        for warning in warnings:
            print(f"   • {warning}")
        print()
    
    # Statistics
    total_sheets = len(data.get('sheets', []))
    total_products = sum(len(sheet.get('products', [])) for sheet in data.get('sheets', []))
    total_cost_estimate = 0
    
    print("📊 STATISTICS:\n")
    print(f"   • Total sheets: {total_sheets}")
    print(f"   • Total products: {total_products}")
    print()
    
    # Sheet breakdown
    print("📑 SHEETS BREAKDOWN:\n")
    for i, sheet in enumerate(data.get('sheets', []), 1):
        area_name = sheet.get('area_name', 'Unknown')
        area_code = sheet.get('area_code', 'N/A')
        products = sheet.get('products', [])
        
        print(f"   {i}. {area_name} ({area_code})")
        print(f"      • Products: {len(products)}")
        
        # Calculate cost per outlet
        cost_per_outlet = sum(
            p.get('quantity_per_outlet', 0) * p.get('unit_price', 0) 
            for p in products
        )
        print(f"      • Cost per outlet: ₹{int(cost_per_outlet):,}")
        
        # Show top 3 expensive items
        sorted_products = sorted(
            products, 
            key=lambda p: p.get('quantity_per_outlet', 0) * p.get('unit_price', 0),
            reverse=True
        )
        
        if sorted_products:
            print(f"      • Top items:")
            for product in sorted_products[:3]:
                name = product.get('product_name', 'Unknown')
                qty = product.get('quantity_per_outlet', 0)
                price = product.get('unit_price', 0)
                total = qty * price
                print(f"        - {name}: {qty} × ₹{int(price):,} = ₹{int(total):,}")
        
        print()
    
    # Metadata
    if 'metadata' in data and isinstance(data['metadata'], dict):
        meta = data['metadata']
        print("📝 METADATA:\n")
        for key, value in meta.items():
            print(f"   • {key}: {value}")
        print()
    
    # Sample calculation
    print("🧮 SAMPLE CALCULATION:\n")
    print("   If you have: 150 rooms, 2 kitchens, 1 bar")
    print()
    
    area_mapping = {
        'GUEST_ROOM': ('rooms', 150),
        'KITCHEN': ('kitchens', 2),
        'BAR': ('bars', 1),
    }
    
    sample_total = 0
    for sheet in data.get('sheets', []):
        area_code = sheet.get('area_code', '').upper()
        if area_code in area_mapping:
            outlet_name, outlet_count = area_mapping[area_code]
            
            cost_per_outlet = sum(
                p.get('quantity_per_outlet', 0) * p.get('unit_price', 0) 
                for p in sheet.get('products', [])
            )
            
            total_cost = cost_per_outlet * outlet_count
            sample_total += total_cost
            
            print(f"   • {sheet.get('area_name')}: {outlet_count} {outlet_name}")
            print(f"     ₹{int(cost_per_outlet):,} per outlet × {outlet_count} = ₹{int(total_cost):,}")
            print()
    
    if sample_total > 0:
        print(f"   📍 Estimated Total: ₹{int(sample_total):,}")
        print()
    
    print("✅ JSON file is ready for upload!")
    print()
    print("Next step:")
    print(f"   python upload_brand_standards_json.py <brand_id> {file_path}")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python validate_brand_json.py <json_file>")
        print()
        print("Example:")
        print("   python validate_brand_json.py taj_standards.json")
        sys.exit(0)
    
    json_file = sys.argv[1]
    load_and_validate(json_file)
