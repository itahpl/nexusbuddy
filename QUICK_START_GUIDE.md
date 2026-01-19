# 🚀 Quick Start Guide - Product Import

## ✅ Migration Status: COMPLETED

Your database is now ready with:
- ✅ 24 Hotel Areas (Guest Room, Kitchen, Spa, etc.)
- ✅ 10 Product Categories
- ✅ Area-based calculation system
- ✅ Auto-generated IDs and timestamps

---

## 📥 Import Your Products (3 Simple Steps)

### Step 1: Use the CSV Template
File: `products_import_template_with_category_ids.csv`

**Important CSV Rules:**
- ✅ Leave `generic_product_id` **BLANK** (auto-generated)
- ✅ Leave `created_at` **BLANK** (auto-generated)
- ✅ Leave `updated_at` **BLANK** (auto-generated)
- ✅ Use valid `category_id` from the list below
- ✅ Make sure `product_code` is **UNIQUE**
- ✅ `specifications` can be blank or `null`

### Step 2: Pick Category IDs

| Category ID | Category Name | Use For |
|-------------|---------------|---------|
| `d71c454d-bee2-4647-974d-865311711c71` | Kitchen Equipment | Ovens, grills, mixers, etc. |
| `af382d3f-02ab-4d84-8a5a-2ca1b92fe83e` | Linen & Textiles | Bed sheets, towels, curtains |
| `ddefdd3c-0e05-4f64-be81-70d4adf27aaf` | Furniture | Beds, chairs, tables, sofas |
| `1467fb39-0163-4324-aad5-56b476c8c313` | Bathroom Amenities | Soap dispensers, shower heads |
| `774efd7a-f774-4d13-92ee-2ba127ecb030` | Waste Management | Trash bins, recycling bins |
| `f9a33cbd-b07f-42dc-8a7f-ee527e4ef8f0` | Cleaning Supplies | Mops, vacuum cleaners, carts |
| `088fecb5-f52d-4145-ae40-0ed039d87bd8` | Tableware & Glassware | Plates, glasses, cutlery |
| `c88ba4d5-da18-4226-a7c3-940d876c75c2` | Guest Room Supplies | Slippers, dental kits, shampoo |
| `aaca7d12-9f17-4117-b39f-6c7e2ce30517` | Electronic Equipment | TVs, phones, safes |
| `f9a9ebda-ccb9-4c1b-8738-ee872d2f9afb` | Lighting | Lamps, bulbs, fixtures |

### Step 3: Import via Admin Panel
1. Open your app → **Admin** → **Generic Products**
2. Click **Import CSV**
3. Upload your CSV file
4. ✅ Import will automatically:
   - Generate UUIDs for products
   - Set timestamps
   - Skip duplicates (if any)
   - Show success count

---

## 🏨 Available Hotel Areas (24 Total)

### 🛏️ Guest Facing:
- Guest Room
- Bathroom
- Balcony
- Corridor / Floor Lobby

### 🍽️ Food & Beverage:
- Restaurant
- Coffee Shop
- Bar / Lounge
- Banquet Hall
- Conference Room
- Kitchen
- Bakery
- Dish Wash Area

### 🧹 Back of House:
- Housekeeping Store
- Laundry
- Engineering / Maintenance
- Staff Changing Room
- Staff Dining

### 🏊 Amenities:
- Reception / Front Desk
- Lobby
- Business Center
- Gym
- Spa
- Swimming Pool
- Public Toilets

---

## 🎯 Example: Map Product to Areas

After importing products, map them to areas:

```sql
-- Example: Map "Trash Bin" to multiple areas
INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
VALUES
  -- Guest Room: 1 per room
  ((SELECT generic_product_id FROM generic_products WHERE product_code = 'TRASH-BIN-30L'),
   (SELECT area_id FROM hotel_areas WHERE area_name = 'Guest Room'),
   true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb),
   
  -- Kitchen: 5 per kitchen
  ((SELECT generic_product_id FROM generic_products WHERE product_code = 'TRASH-BIN-120L'),
   (SELECT area_id FROM hotel_areas WHERE area_name = 'Kitchen'),
   true, 5, '{"type": "per_kitchen", "multiplier": 5}'::jsonb);
```

---

## 🧪 Test Your Import

After importing, verify:

```sql
-- Check imported products
SELECT product_name, product_code, category_id, is_active 
FROM generic_products 
ORDER BY product_name;

-- Check product count
SELECT COUNT(*) as total_products FROM generic_products;

-- View products with categories
SELECT 
    gp.product_name,
    gp.product_code,
    pc.category_name
FROM generic_products gp
LEFT JOIN product_categories pc ON gp.category_id = pc.category_id
ORDER BY pc.category_name, gp.product_name;
```

---

## 🆘 Troubleshooting

### Error: "Duplicate key violates unique constraint"
- **Cause:** `product_code` already exists
- **Solution:** Use the "Truncate table before import" checkbox to clear all products first

### Error: "Invalid category_id"
- **Cause:** Category ID doesn't exist in database
- **Solution:** Use one of the 10 category IDs from the table above

### Error: "Headers don't match"
- **Cause:** CSV column names are wrong
- **Solution:** Use exact column names:
  ```
  generic_product_id,category_id,product_name,product_code,description,specifications,unit_of_measurement,is_active,created_at,updated_at
  ```

---

## 📞 Quick Commands

### Get all categories with IDs:
```sql
SELECT category_id, category_name FROM product_categories ORDER BY category_name;
```

### Get all areas with IDs:
```sql
SELECT area_id, area_name, area_type FROM hotel_areas ORDER BY area_type, area_name;
```

### Count products by category:
```sql
SELECT 
    pc.category_name,
    COUNT(gp.generic_product_id) as product_count
FROM product_categories pc
LEFT JOIN generic_products gp ON pc.category_id = gp.category_id
GROUP BY pc.category_name
ORDER BY product_count DESC;
```

---

## ✨ What's New?

**Before Migration:**
- Products → Simple table
- No area mapping
- Manual BOQ calculation

**After Migration:**
- ✅ Products → Mapped to multiple areas
- ✅ Each area has calculation formula
- ✅ BOQ auto-calculates from facility data
- ✅ Support for product variants
- ✅ Area-type categorization

---

**🎉 Ready to Import! Use the template CSV and start adding your products.**
