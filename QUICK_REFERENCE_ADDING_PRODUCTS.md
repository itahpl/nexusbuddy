# Quick Reference: Adding Products to Your Database

## ✅ Database is Ready!

Your database now has:
- ✅ 21 product categories (Furniture, Linen, Bathroom, Amenities, etc.)
- ✅ 24 hotel areas (Guest Room, Restaurant, Kitchen, Lobby, etc.)
- ✅ 33 sample products with PAR levels
- ✅ Auto-generated UUIDs (no manual entry needed!)
- ✅ Helper views for dropdowns

---

## 🚀 Quick Start: Add a Product (3 Ways)

### Method 1: API Call (Fastest for testing)

```bash
# Add a product via API
curl -X POST "http://localhost:8000/api/v1/admin/tables/generic_products/rows" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "category_id": "GET_FROM_CATEGORY_DROPDOWN",
    "product_name": "Dinner Plate",
    "product_code": "PLATE-DINNER",
    "unit_of_measurement": "pcs",
    "description": "20 PAR per restaurant",
    "is_active": true
  }'

# Note: No need to provide generic_product_id, created_at, updated_at!
```

### Method 2: SQL Insert (Fastest for bulk)

```sql
-- Step 1: Get category ID
SELECT category_id, category_name 
FROM product_categories 
WHERE category_name = 'Tableware';

-- Step 2: Insert product (IDs auto-generate!)
INSERT INTO generic_products (
    category_id, 
    product_name, 
    product_code, 
    unit_of_measurement,
    description,
    is_active
) VALUES (
    'CATEGORY_UUID_FROM_STEP_1',
    'Dinner Plate',
    'PLATE-DINNER',
    'pcs',
    '20 PAR per restaurant',
    true
);

-- Step 3: Map to area
SELECT area_id FROM hotel_areas WHERE area_name = 'Restaurant';

INSERT INTO generic_product_areas (
    generic_product_id,
    area_id,
    is_essential,
    typical_quantity,
    calculation_formula
) VALUES (
    (SELECT generic_product_id FROM generic_products WHERE product_code = 'PLATE-DINNER'),
    'AREA_UUID_FROM_STEP_3',
    true,
    20,
    '{"type": "per_restaurant", "multiplier": 20, "par": true}'::jsonb
);
```

### Method 3: Admin UI (Coming soon - after dropdown implementation)

```
1. Go to Add Product Form
2. Fill in:
   - Product Name: Dinner Plate
   - Product Code: PLATE-DINNER
   - Category: [Dropdown] Select "Tableware"  ← Shows name, not UUID!
   - Unit: pcs
   - Description: 20 PAR per restaurant
   - Active: ✓
3. Click Save
4. System auto-generates:
   - generic_product_id
   - created_at
   - updated_at
```

---

## 📋 Cheat Sheet: Category IDs

Instead of looking up UUIDs every time, use this query:

```sql
-- Get all category IDs with names
SELECT 
    category_id,
    category_name,
    'Copy this UUID for ' || category_name as hint
FROM product_categories
ORDER BY category_name;
```

Save the output and reference it when doing manual inserts!

---

## 📊 Cheat Sheet: Area IDs

```sql
-- Get all area IDs with names
SELECT 
    area_id,
    area_name,
    area_type,
    'Copy this UUID for ' || area_name as hint
FROM hotel_areas
ORDER BY area_type, area_name;
```

---

## 🎯 Common Tasks

### Task 1: Add Guest Room Product with PAR Level

```sql
-- Example: Add "Desk Lamp" (2 PAR)

-- Get category
SELECT category_id FROM product_categories WHERE category_name = 'Electrical - Guest Room';

-- Insert product
INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, description, is_active)
VALUES (
    'CATEGORY_ID_HERE',
    'Desk Lamp',
    'LAMP-DESK',
    'pcs',
    '2 PAR per room',
    true
) RETURNING generic_product_id;

-- Map to Guest Room
INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
VALUES (
    'PRODUCT_ID_FROM_ABOVE',
    (SELECT area_id FROM hotel_areas WHERE area_name = 'Guest Room'),
    true,
    2,
    '{"type": "per_room", "multiplier": 2, "par": true}'::jsonb
);
```

### Task 2: Add Kitchen Equipment (No PAR)

```sql
-- Example: Add "Industrial Oven"

INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
VALUES (
    (SELECT category_id FROM product_categories WHERE category_name = 'Kitchen Equipment'),
    'Industrial Oven',
    'OVEN-INDUSTRIAL',
    'pcs',
    true
) RETURNING generic_product_id;

-- Map to Kitchen (1 unit, no PAR)
INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
VALUES (
    'PRODUCT_ID_FROM_ABOVE',
    (SELECT area_id FROM hotel_areas WHERE area_name = 'Kitchen'),
    true,
    1,
    '{"type": "per_kitchen", "multiplier": 1}'::jsonb
);
```

### Task 3: Add Product to Multiple Areas

```sql
-- Example: Add "Fire Extinguisher" to Guest Room, Kitchen, Lobby

-- Insert product once
INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
VALUES (
    (SELECT category_id FROM product_categories WHERE category_name = 'Housekeeping Equipment'),
    'Fire Extinguisher',
    'FIRE-EXT',
    'pcs',
    true
) RETURNING generic_product_id;

-- Map to multiple areas
INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
VALUES
    ('PRODUCT_ID', (SELECT area_id FROM hotel_areas WHERE area_name = 'Guest Room'), true, 1, '{"type": "per_floor", "multiplier": 2}'::jsonb),
    ('PRODUCT_ID', (SELECT area_id FROM hotel_areas WHERE area_name = 'Kitchen'), true, 2, '{"type": "per_kitchen", "multiplier": 2}'::jsonb),
    ('PRODUCT_ID', (SELECT area_id FROM hotel_areas WHERE area_name = 'Lobby'), true, 1, '{"type": "per_lobby", "multiplier": 1}'::jsonb);
```

---

## 📝 CSV Import Template

Save as `products_to_import.csv`:

```csv
category_name,product_name,product_code,unit_of_measurement,description,is_active
Tableware,Dinner Plate,PLATE-DINNER,pcs,20 PAR per restaurant,true
Tableware,Soup Bowl,BOWL-SOUP,pcs,20 PAR per restaurant,true
Tableware,Wine Glass,GLASS-WINE,pcs,30 PAR per bar,true
Kitchen Utensils,Chef Knife,KNIFE-CHEF,pcs,,true
Kitchen Utensils,Cutting Board,BOARD-CUT,pcs,,true
```

Then use a script to import (convert category names to UUIDs first).

---

## 🔍 Verification Queries

### See All Products

```sql
SELECT * FROM vw_products_master_list
ORDER BY area_name, category_name, product_name;
```

### Products by Category

```sql
SELECT 
    pc.category_name,
    gp.product_name,
    gp.product_code,
    gp.description as par_info
FROM generic_products gp
JOIN product_categories pc ON gp.category_id = pc.category_id
WHERE pc.category_name = 'Linen - Guest Room'
ORDER BY gp.product_name;
```

### Products by Area

```sql
SELECT 
    ha.area_name,
    gp.product_name,
    gpa.typical_quantity,
    gp.description as par_info
FROM generic_product_areas gpa
JOIN generic_products gp ON gpa.generic_product_id = gp.generic_product_id
JOIN hotel_areas ha ON gpa.area_id = ha.area_id
WHERE ha.area_name = 'Guest Room'
ORDER BY gp.product_name;
```

### Products with PAR Levels

```sql
SELECT 
    product_name,
    description,
    typical_quantity
FROM vw_products_master_list
WHERE par_info IS NOT NULL
ORDER BY typical_quantity DESC, product_name;
```

### Products Without Area Mapping

```sql
SELECT 
    gp.product_name,
    pc.category_name
FROM generic_products gp
JOIN product_categories pc ON gp.category_id = pc.category_id
WHERE NOT EXISTS (
    SELECT 1 FROM generic_product_areas gpa 
    WHERE gpa.generic_product_id = gp.generic_product_id
)
ORDER BY pc.category_name, gp.product_name;
```

---

## 🎨 PAR Level Patterns

| PAR Level | Usage | Examples |
|-----------|-------|----------|
| 1 PAR | Equipment, Furniture | Bed, TV, Desk, Wardrobe |
| 2 PAR | Moderate turnover | Pillow, Blanket, Bath Mat, Remote |
| 3 PAR | High turnover linen | Bed Sheet, Towels, Duvet Cover |
| 5 PAR | Daily consumables | Shampoo, Soap, Dental Kit |
| 10+ PAR | Restaurant items | Plates, Bowls, Glassware |
| 20+ PAR | High-volume items | Napkins, Cutlery sets |

Formula in `calculation_formula`:
```json
{
  "type": "per_room",  // or per_bathroom, per_restaurant, etc.
  "multiplier": 3,     // PAR level
  "par": true          // Flag to indicate it's a PAR item
}
```

---

## 📞 Need Help?

### View Available Categories

```sql
SELECT category_name FROM product_categories ORDER BY category_name;
```

### View Available Areas

```sql
SELECT area_name, area_type FROM hotel_areas ORDER BY area_type, area_name;
```

### View Sample Products

```sql
SELECT * FROM vw_products_master_list LIMIT 10;
```

### Check Auto-Generated Columns

```sql
-- This should work (no UUIDs or timestamps needed):
INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
VALUES (
    (SELECT category_id FROM product_categories LIMIT 1),
    'Test Product',
    'TEST-001',
    'pcs',
    true
) RETURNING *;  -- See auto-generated values!

-- Clean up test:
DELETE FROM generic_products WHERE product_code = 'TEST-001';
```

---

## 🏁 You're All Set!

**Current Status:**
- ✅ Database ready with all structures
- ✅ 21 categories available
- ✅ 24 areas available
- ✅ Auto-generation working
- ✅ Sample products loaded
- ✅ PAR levels supported

**Next Action:**
Choose your method (API, SQL, or UI) and start adding products! 🚀

**Estimated Time:**
- Add 50 products: 1-2 hours (SQL bulk insert)
- Add 50 products: 2-3 hours (API calls)
- Add 50 products: 3-4 hours (Manual UI after dropdown implementation)

---

**Questions?** Run the verification queries above to check your data! 📊
