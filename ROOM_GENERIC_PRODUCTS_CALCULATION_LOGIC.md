# Room Generic Products - Calculation Logic Guide

## Overview
The `room_genric_products` table stores product formulas in TEXT fields that need to be parsed and calculated during BOQ generation based on hotel properties.

## Calculation Formula Patterns

### 1. **Fixed Quantity Formulas** (`qty_per_room`)
- `"1 1"` → 1 unit per room
- `"1 1.05"` → 1.05 units per room
- `"1 2"` → 2 units per room
- `"1 1.1"` → 1.1 units per room

**Calculation:**
```python
final_qty = float(formula.split()[1]) * total_rooms
```

### 2. **Ratio-Based Formulas** (`qty_per_room` or `par_level`)
- `"1 per 50 room"` → 1 unit for every 50 rooms
- `"1 per 100 room"` → 1 unit for every 100 rooms
- `"1 crib per 50 room"` → 1 crib for every 50 rooms
- `"1 bed per 20 room"` → 1 bed for every 20 rooms
- `"1 Per 100 Room 1 Unit"` → 1 unit for every 100 rooms

**Calculation:**
```python
import re
match = re.search(r'(\d+)\s+per\s+(\d+)\s+room', formula, re.IGNORECASE)
if match:
    units_per_ratio = int(match.group(1))
    room_ratio = int(match.group(2))
    final_qty = math.ceil(total_rooms / room_ratio) * units_per_ratio
```

### 3. **Percentage-Based Formulas** (`par_level`)
- `"5% of the room"` → 5% of total rooms
- `"2% of the room"` → 2% of total rooms

**Calculation:**
```python
match = re.search(r'(\d+)%\s+of\s+the\s+room', formula)
if match:
    percentage = int(match.group(1))
    final_qty = math.ceil((total_rooms * percentage) / 100)
```

### 4. **Conditional Formulas** (`qty_per_room`)
- `"1 4 Par for no on site laundry | 3 Par for on site laundry"`

**Calculation:**
```python
if '|' in formula:
    parts = formula.split('|')
    if hotel_has_onsite_laundry:
        # Parse "3 Par for on site laundry"
        par_level = 3
    else:
        # Parse "4 Par for no on site laundry"
        par_level = 4
    final_qty = par_level * total_rooms
```

### 5. **Par Level Multiplier Formulas** (`par_level`)
- `"1 3 Par"` → 3 par level per room
- `"Available for 10 Adults x 3 par level (Minimum Standard)"`
- `"Available for 10 Kids x 3 par level (Minimum Standard)"`

**Calculation:**
```python
# Simple par
match = re.search(r'(\d+)\s+Par', formula)
if match:
    par_level = int(match.group(1))
    final_qty = par_level * total_rooms

# Adults/Kids based
match = re.search(r'(\d+)\s+(Adults|Kids)\s+x\s+(\d+)\s+par\s+level', formula, re.IGNORECASE)
if match:
    people_count = int(match.group(1))
    par_multiplier = int(match.group(3))
    # Calculate based on expected occupancy
    final_qty = math.ceil(total_rooms / 10) * people_count * par_multiplier
```

### 6. **Pre-Opening Supply Formulas** (`par_level`)
- `"Pre-opening: 90-day supply (Minimum)"`

**Calculation:**
```python
if 'Pre-opening' in formula and 'day supply' in formula:
    match = re.search(r'(\d+)-day\s+supply', formula)
    if match:
        days = int(match.group(1))
        # Calculate based on expected daily usage
        daily_usage_per_room = 1  # Or get from product config
        final_qty = total_rooms * daily_usage_per_room * days
```

## Python Calculation Function

```python
import re
import math

def calculate_product_quantity(
    formula: str,
    total_rooms: int,
    hotel_properties: dict
) -> int:
    """
    Calculate final product quantity based on formula and hotel properties.
    
    Args:
        formula: The calculation formula from qty_per_room or par_level
        total_rooms: Total number of rooms in the hotel
        hotel_properties: Dict containing:
            - has_onsite_laundry: bool
            - bed_count: int (optional)
            - expected_occupancy_rate: float (optional)
    
    Returns:
        Calculated quantity (rounded up to nearest integer)
    """
    if not formula or formula.strip() == '':
        return 0
    
    formula = formula.strip()
    
    # Pattern 1: Fixed quantity per room (e.g., "1 1.05")
    simple_match = re.match(r'^(\d+)\s+([\d.]+)$', formula)
    if simple_match:
        qty = float(simple_match.group(2))
        return math.ceil(qty * total_rooms)
    
    # Pattern 2: Ratio-based (e.g., "1 per 50 room")
    ratio_match = re.search(r'(\d+)\s+per\s+(\d+)\s+room', formula, re.IGNORECASE)
    if ratio_match:
        units = int(ratio_match.group(1))
        ratio = int(ratio_match.group(2))
        return math.ceil(total_rooms / ratio) * units
    
    # Pattern 3: Percentage-based (e.g., "5% of the room")
    percent_match = re.search(r'(\d+)%\s+of\s+the\s+room', formula, re.IGNORECASE)
    if percent_match:
        percentage = int(percent_match.group(1))
        return math.ceil((total_rooms * percentage) / 100)
    
    # Pattern 4: Conditional laundry (e.g., "1 4 Par for no on site laundry | 3 Par for on site laundry")
    if '|' in formula:
        parts = [p.strip() for p in formula.split('|')]
        has_laundry = hotel_properties.get('has_onsite_laundry', False)
        
        for part in parts:
            if has_laundry and 'on site laundry' in part.lower() and 'no' not in part.lower():
                par_match = re.search(r'(\d+)\s+Par', part)
                if par_match:
                    return int(par_match.group(1)) * total_rooms
            elif not has_laundry and 'no on site laundry' in part.lower():
                par_match = re.search(r'(\d+)\s+Par', part)
                if par_match:
                    return int(par_match.group(1)) * total_rooms
    
    # Pattern 5: Par level multiplier (e.g., "1 3 Par")
    par_match = re.search(r'(\d+)\s+(\d+)\s+Par', formula)
    if par_match:
        par_level = int(par_match.group(2))
        return par_level * total_rooms
    
    # Pattern 6: Adults/Kids par level (e.g., "Available for 10 Adults x 3 par level")
    people_match = re.search(r'(\d+)\s+(Adults|Kids)\s+x\s+(\d+)\s+par\s+level', formula, re.IGNORECASE)
    if people_match:
        people_count = int(people_match.group(1))
        par_multiplier = int(people_match.group(3))
        # Assume 1 set per 10 rooms minimum
        return math.ceil(total_rooms / 10) * people_count * par_multiplier
    
    # Pattern 7: Pre-opening supply (e.g., "Pre-opening: 90-day supply")
    preopen_match = re.search(r'(\d+)-day\s+supply', formula, re.IGNORECASE)
    if preopen_match:
        days = int(preopen_match.group(1))
        # Assume 1 per room per day usage
        return total_rooms * days
    
    # Default: treat as 1 per room if no pattern matches
    return total_rooms


def get_brand_product_model(
    product_row: dict,
    hotel_chain: str,
    hotel_brand: str
) -> str:
    """
    Get the product model number for a specific hotel chain/brand.
    
    Args:
        product_row: Row from room_genric_products table
        hotel_chain: Chain name (e.g., "IHG", "MARRIOTT")
        hotel_brand: Brand name (e.g., "Holiday Inn", "Marriott")
    
    Returns:
        Product model number or None if not applicable
    """
    # Map chain + brand to column name
    column_map = {
        ('IHG', 'Holiday Inn Express'): 'ihg_holiday_inn_express',
        ('IHG', 'Holiday Inn'): 'ihg_holiday_inn',
        ('IHG', 'Vocco'): 'ihg_vocco',
        ('IHG', 'Crown Plaza'): 'ihg_crown_plaza',
        ('ACCOR', 'Mercure'): 'accor_mercure_grand_mercure',
        ('ACCOR', 'Grand Mercure'): 'accor_mercure_grand_mercure',
        ('ACCOR', 'Novotel'): 'accor_novotel',
        ('MARRIOTT', 'FFI'): 'marriott_ffi',
        ('MARRIOTT', 'FBS'): 'marriott_fbs',
        ('MARRIOTT', 'CY'): 'marriott_cy',
        ('MARRIOTT', 'LM'): 'marriott_lm',
        ('MARRIOTT', 'Marriott'): 'marriott_marriott',
        ('MARRIOTT', 'Westin'): 'marriott_westin',
        ('MARRIOTT', 'JW'): 'marriott_jw',
        ('HYATT', 'Hyatt Place'): 'hyatt_hyatt_place',
        ('HYATT', 'Hyatt Centric'): 'hyatt_hyatt_centric',
        ('HYATT', 'Hyatt Regency'): 'hyatt_hyatt_regency',
        ('HILTON', 'Spark'): 'hilton_spark',
        ('HILTON', 'Hampton'): 'hilton_hampton',
        ('HILTON', 'HGI'): 'hilton_hgi',
        ('HILTON', 'DTH'): 'hilton_dth',
        ('HILTON', 'Hilton'): 'hilton_hilton',
    }
    
    column_name = column_map.get((hotel_chain.upper(), hotel_brand))
    if column_name:
        return product_row.get(column_name)
    
    return None
```

## BOQ Generation Workflow

### Step 1: Filter Products by Hotel Tier
```sql
SELECT * FROM room_genric_products
WHERE 
    (select_tier = 'Yes' AND :hotel_tier = 'Select')
    OR (premium_tier = 'Yes' AND :hotel_tier = 'Premium')
    OR (luxury_tier = 'Yes' AND :hotel_tier = 'Luxury')
    OR (service_apartment_tier = 'Yes' AND :hotel_tier = 'Service Apartment');
```

### Step 2: For Each Product, Get Brand-Specific Model
```python
model_number = get_brand_product_model(
    product_row,
    hotel_chain='MARRIOTT',
    hotel_brand='Westin'
)
```

### Step 3: Calculate Quantity
```python
# Calculate from qty_per_room
qty = calculate_product_quantity(
    formula=product_row['qty_per_room'],
    total_rooms=150,
    hotel_properties={
        'has_onsite_laundry': True,
        'bed_count': 150
    }
)

# Then apply par_level if specified
if product_row['par_level']:
    par_qty = calculate_product_quantity(
        formula=product_row['par_level'],
        total_rooms=150,
        hotel_properties={'has_onsite_laundry': True}
    )
    # Final qty might be qty * par_level or use par_level logic directly
    final_qty = max(qty, par_qty)  # Or use appropriate logic
```

### Step 4: Create BOQ Line Item
```python
boq_item = {
    'product_name': product_row['generic_product_name'],
    'category': product_row['category'],
    'model_number': model_number,
    'quantity': final_qty,
    'determining_logic': product_row['determining_logic']
}
```

## Required Hotel Properties for Calculations

When generating BOQ, you need these hotel properties:
- `total_rooms` (int) - Total room count
- `hotel_tier` (str) - Select/Premium/Luxury/Service Apartment
- `hotel_chain` (str) - IHG/ACCOR/MARRIOTT/HYATT/HILTON
- `hotel_brand` (str) - Specific brand name
- `has_onsite_laundry` (bool) - For conditional calculations
- `bed_count` (int) - Optional, for bed-based calculations
- `expected_occupancy_rate` (float) - Optional, for occupancy-based calculations

## Next Steps

1. **Upload data** to `room_genric_products` table
2. **Test calculations** with sample hotels
3. **Integrate** into conversational BOQ generation flow
4. **Add validation** for formula parsing errors
5. **Create UI** to preview calculated quantities before finalizing BOQ
