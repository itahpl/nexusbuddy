"""
Convert Excel BOQ to JSON format for brand standards.

This script helps you convert your Excel BOQ files into the JSON format
needed for brand standards upload.

Fixed Structure:
- Header row: Row 10
- Data columns: Start from column AB until blank column in row 10
- Each sheet becomes one area in standards

Requirements:
    pip install openpyxl

Usage:
    python excel_to_brand_json.py <excel_file> <output_json_file>
    
Example:
    python excel_to_brand_json.py "Taj_BOQ.xlsx" "taj_standards.json"
"""

import sys
import json
from openpyxl import load_workbook
from typing import List, Dict, Any

# ============================================================================
# CONFIGURATION - UPDATE THESE VARIABLES
# ============================================================================
INPUT_EXCEL_FILE = r"C:/Users/PC/Desktop/Prototype - Taj.xlsx"  # Update with your Excel file path
OUTPUT_JSON_FILE = r"D:/AI/brand_standards.json"  # Update with desired output path
# ============================================================================

def read_excel_boq(file_path: str):
    """Read Excel file using openpyxl."""
    try:
        workbook = load_workbook(file_path, data_only=True)
        print(f"✅ Loaded Excel file: {file_path}")
        print(f"   Found {len(workbook.sheetnames)} sheets: {workbook.sheetnames}")
        return workbook
    except FileNotFoundError:
        print(f"❌ Error: File not found: {file_path}")
        sys.exit(1)
    except Exception as e:
        print(f"❌ Error reading Excel: {str(e)}")
        sys.exit(1)

def get_column_letter(col_num):
    """Convert column number to Excel letter (1='A', 27='AA')."""
    letter = ''
    while col_num > 0:
        col_num, remainder = divmod(col_num - 1, 26)
        letter = chr(65 + remainder) + letter
    return letter

def get_column_number(col_letter):
    """Convert Excel column letter to number ('A'=1, 'AB'=28)."""
    num = 0
    for char in col_letter:
        num = num * 26 + (ord(char.upper()) - ord('A') + 1)
    return num

def convert_sheet_to_products(sheet, sheet_name: str) -> List[Dict[str, Any]]:
    """Convert Excel sheet to products list.
    
    Fixed structure:
    - Header row: Row 10
    - Data columns: Start from column AB until blank in row 10
    - All subsequent rows are product data (no blank row limit)
    """
    
    products = []
    
    HEADER_ROW = 10
    START_COLUMN = 'AB'  # Column AB
    
    start_col_num = get_column_number(START_COLUMN)
    
    # Find the last column with header (stop at first blank in row 10)
    print(f"   📍 Scanning columns from {START_COLUMN} (row {HEADER_ROW})...")
    
    headers = []
    header_col_nums = []
    
    col_num = start_col_num
    while True:
        cell_value = sheet.cell(row=HEADER_ROW, column=col_num).value
        
        if cell_value is None or str(cell_value).strip() == '':
            # Found blank column, stop here
            break
        
        headers.append(str(cell_value).strip().lower())
        header_col_nums.append(col_num)
        col_num += 1
    
    if not headers:
        print(f"   ⚠️  No headers found starting from column {START_COLUMN} row {HEADER_ROW}")
        return products
    
    print(f"   ✅ Found {len(headers)} columns: {headers}")
    
    # Map column names to standard fields (flexible matching)
    column_mapping = {
        'product_name': ['product name', 'item name', 'product', 'item', 'description', 'name'],
        'model_no': ['model no', 'model number', 'model', 'model no.', 'part no', 'part number'],
        'specification': ['specification', 'spec', 'specifications', 'details', 'description'],
        'unit': ['unit', 'uom', 'unit of measurement', 'units'],
        'quantity_per_outlet': ['quantity per outlet', 'qty per outlet', 'quantity', 'qty', 'qty/outlet'],
        'unit_price': ['unit price', 'price', 'rate', 'unit rate', 'cost'],
        'brand': ['brand', 'make', 'manufacturer'],
        'category': ['category', 'type', 'product category', 'class']
    }
    
    # Find actual column indices
    field_to_col_index = {}
    for field, possible_names in column_mapping.items():
        for i, header in enumerate(headers):
            if any(possible in header for possible in possible_names):
                field_to_col_index[field] = header_col_nums[i]
                print(f"   📌 Mapped '{header}' → {field}")
                break
    
    # Check required fields
    required = ['product_name', 'quantity_per_outlet', 'unit_price']
    missing = [f for f in required if f not in field_to_col_index]
    
    if missing:
        print(f"   ⚠️  Warning: Missing required fields: {missing}")
        print(f"   Available headers: {headers}")
        print(f"   Skipping this sheet...")
        return products
    
    # Read data rows (starting from row 11 to end of sheet)
    data_start_row = HEADER_ROW + 1
    max_row = sheet.max_row
    print(f"   📖 Reading data from row {data_start_row} to {max_row} (all rows, skipping blanks)...")
    
    row_num = data_start_row
    
    while row_num <= max_row:
        try:
            # Check if row has any data in the product name column
            product_name_col = field_to_col_index.get('product_name')
            product_name_value = sheet.cell(row=row_num, column=product_name_col).value
            
            if product_name_value is None or str(product_name_value).strip() == '':
                # Skip blank rows but continue to end
                row_num += 1
                continue
            
            # Extract product data
            product = {
                'product_name': str(product_name_value).strip(),
            }
            
            # Quantity per outlet (required)
            qty_col = field_to_col_index.get('quantity_per_outlet')
            qty_value = sheet.cell(row=row_num, column=qty_col).value
            try:
                product['quantity_per_outlet'] = float(qty_value) if qty_value else 0.0
            except (ValueError, TypeError):
                product['quantity_per_outlet'] = 0.0
            
            # Unit price (required)
            price_col = field_to_col_index.get('unit_price')
            price_value = sheet.cell(row=row_num, column=price_col).value
            try:
                product['unit_price'] = float(price_value) if price_value else 0.0
            except (ValueError, TypeError):
                product['unit_price'] = 0.0
            
            # Optional fields
            if 'model_no' in field_to_col_index:
                model_value = sheet.cell(row=row_num, column=field_to_col_index['model_no']).value
                if model_value:
                    product['model_no'] = str(model_value).strip()
            
            if 'specification' in field_to_col_index:
                spec_value = sheet.cell(row=row_num, column=field_to_col_index['specification']).value
                if spec_value:
                    product['specification'] = str(spec_value).strip()
            
            if 'unit' in field_to_col_index:
                unit_value = sheet.cell(row=row_num, column=field_to_col_index['unit']).value
                product['unit'] = str(unit_value).strip() if unit_value else 'piece'
            else:
                product['unit'] = 'piece'
            
            if 'brand' in field_to_col_index:
                brand_value = sheet.cell(row=row_num, column=field_to_col_index['brand']).value
                if brand_value:
                    product['brand'] = str(brand_value).strip()
            
            if 'category' in field_to_col_index:
                category_value = sheet.cell(row=row_num, column=field_to_col_index['category']).value
                if category_value:
                    product['category'] = str(category_value).strip()
            
            products.append(product)
            
        except Exception as e:
            print(f"   ⚠️  Warning: Error processing row {row_num}: {str(e)}")
        
        row_num += 1
    
    print(f"   ✅ Extracted {len(products)} products from rows {data_start_row} to {max_row}")
    
    return products

def convert_excel_to_standards(workbook) -> Dict[str, Any]:
    """Convert Excel sheets to brand standards format."""
    
    sheets = []
    skipped_sheets = []
    
    # Skip summary/metadata sheets
    skip_keywords = ['summary', 'total', 'index', 'cover', 'metadata', 'info']
    
    for sheet_name in workbook.sheetnames:
        # Skip sheets with summary keywords
        if any(keyword in sheet_name.lower() for keyword in skip_keywords):
            skipped_sheets.append(sheet_name)
            print(f"⏭️  Skipping sheet: {sheet_name} (appears to be summary/metadata)")
            continue
        
        print(f"\n📄 Processing sheet: {sheet_name}")
        
        sheet = workbook[sheet_name]
        products = convert_sheet_to_products(sheet, sheet_name)
        
        if not products:
            skipped_sheets.append(sheet_name)
            print(f"   ⚠️  No products found, skipping")
            continue
        
        # Sheet name is used as-is (no area_code mapping)
        sheet_data = {
            'sheet_name': sheet_name,
            'products': products
        }
        
        sheets.append(sheet_data)
        print(f"   ✅ Converted {len(products)} products")
    
    # Create standards structure
    from datetime import datetime
    
    standards = {
        'sheets': sheets,
        'metadata': {
            'source_hotel': 'TO_BE_UPDATED',
            'total_rooms': 0,
            'star_rating': 5,
            'last_updated': datetime.now().strftime('%Y-%m-%d'),
            'extracted_by': 'Excel Conversion Script v2.0',
            'notes': f'Converted from Excel (fixed structure: header row 10, columns from AB). Processed {len(sheets)} sheets, skipped {len(skipped_sheets)} sheets.'
        }
    }
    
    return standards

def save_json(data: Dict[str, Any], output_file: str):
    """Save data as JSON file."""
    with open(output_file, 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
    print(f"\n✅ Saved to: {output_file}")

def main():
    print("=" * 80)
    print("Excel BOQ to Brand Standards JSON Converter")
    print("=" * 80)
    print()
    
    # Check if command line arguments provided, otherwise use config variables
    if len(sys.argv) >= 2:
        # Command line mode
        excel_file = sys.argv[1]
        output_file = sys.argv[2] if len(sys.argv) > 2 else excel_file.replace('.xlsx', '_standards.json').replace('.xls', '_standards.json')
    else:
        # Config variable mode - check if files are configured
        if INPUT_EXCEL_FILE == r"C:\Users\PC\Desktop\Prototype - Taj.xlsx":
            print("❌ Please update INPUT_EXCEL_FILE variable at the top of the script")
            print()
            print("Option 1 - Update variables at top of script:")
            print("  INPUT_EXCEL_FILE = r\"D:\\path\\to\\your\\file.xlsx\"")
            print("  OUTPUT_JSON_FILE = r\"D:\\path\\to\\output.json\"")
            print()
            print("Option 2 - Use command line:")
            print("  python excel_to_brand_json.py <excel_file> [output_json]")
            print()
            print("Examples:")
            print("  python excel_to_brand_json.py \"Taj_BOQ.xlsx\"")
            print("  python excel_to_brand_json.py \"Taj_BOQ.xlsx\" \"taj_standards.json\"")
            print()
            print("📋 Expected Excel Structure (FIXED FORMAT):")
            print("  • Each sheet = One area")
            print("  • Header Row: Row 10")
            print("  • Data Columns: Start from column AB until blank column in row 10")
            print("  • Data Rows: Row 11 onwards (reads ALL rows, skips blanks)")
            print()
            print("  Required columns (flexible names):")
            print("    - Product Name / Item Name")
            print("    - Quantity per Outlet / Qty per Outlet")
            print("    - Unit Price / Price / Rate")
            print()
            print("  Optional columns:")
            print("    - Model No / Model Number")
            print("    - Specification / Spec")
            print("    - Unit / UOM")
            print("    - Brand / Make")
            print("    - Category / Type")
            sys.exit(0)
        
        # Use configured variables
        excel_file = INPUT_EXCEL_FILE
        output_file = OUTPUT_JSON_FILE
        print("📝 Using configured file paths from script variables")
    
    print(f"📂 Input:  {excel_file}")
    print(f"📂 Output: {output_file}")
    print()
    print("📋 Excel Structure Expected:")
    print("   • Header Row: Row 10")
    print("   • Data Columns: Start from column AB until blank column")
    print("   • Data Rows: Row 11 onwards (ALL rows, blank rows skipped)")
    print()
    
    # Read Excel
    workbook = read_excel_boq(excel_file)
    
    # Convert to standards format
    print("\n🔄 Converting to brand standards format...")
    standards = convert_excel_to_standards(workbook)
    
    # Save JSON
    save_json(standards, output_file)
    
    # Summary
    total_sheets = len(standards['sheets'])
    total_products = sum(len(sheet['products']) for sheet in standards['sheets'])
    
    print("\n📊 Conversion Summary:")
    print(f"   • Total sheets: {total_sheets}")
    print(f"   • Total products: {total_products}")
    print()
    print("📑 Sheets converted:")
    for sheet in standards['sheets']:
        print(f"   • {sheet['sheet_name']}: {len(sheet['products'])} products")
    
    print("\n⚠️  Important: Please review and update metadata in the JSON file:")
    print("   • source_hotel")
    print("   • total_rooms")
    print("   • star_rating")
    print()
    print("✅ Next step: Upload using:")
    print(f"   python upload_brand_standards_json.py <brand_id> {output_file}")

if __name__ == "__main__":
    main()
