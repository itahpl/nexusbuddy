# Quick Start: Brand Standards Upload

## 🚀 3-Step Process

### Step 1: Convert Excel BOQ to JSON

```bash
# Install required package (one time only)
pip install openpyxl pandas

# Convert your Excel BOQ to JSON
python excel_to_brand_json.py "Taj_BOQ.xlsx" "taj_standards.json"
```

**What it does:**
- Reads all sheets from your Excel file
- Each sheet = One area (Kitchen, Bar, Guest Room, etc.)
- Converts to JSON format automatically
- Detects column names flexibly (works with different formats)

### Step 2: Review & Edit the JSON

Open the generated JSON file and update metadata:

```json
{
  "sheets": [...],
  "metadata": {
    "source_hotel": "Taj Palace Mumbai",  // ← Update this
    "total_rooms": 300,                    // ← Update this
    "star_rating": 5,                      // ← Update this
    "property_type": "luxury",
    "city": "Mumbai",
    "last_updated": "2024-12-27"
  }
}
```

### Step 3: Upload to Database

```bash
# List brands to find the brand_id
python upload_brand_standards_json.py --list

# Upload the JSON
python upload_brand_standards_json.py "brand-id-here" "taj_standards.json"
```

---

## 📋 Excel Format Requirements

Your Excel file should have:

### ✅ Required Columns (flexible naming):
- **Product Name** (or: Item Name, Product, Item)
- **Quantity per Outlet** (or: Qty per Outlet, Quantity)
- **Unit Price** (or: Price, Rate)

### ✅ Optional Columns:
- Model No (or: Model Number, Model)
- Specification (or: Spec, Description)
- Unit (or: UOM) - defaults to "piece"
- Brand (or: Make, Manufacturer)
- Category (or: Type)

### 📄 Sheet Structure:

```
Taj_BOQ.xlsx
├── Guest Room         ← Will become "Guest Room" area
├── Kitchen            ← Will become "Kitchen" area
├── Bar                ← Will become "Bar" area
├── Restaurant         ← Will become "Restaurant" area
└── Summary            ← Will be skipped automatically
```

---

## 📝 Example Excel Layout

**Sheet: Guest Room**

| Product Name | Model No | Specification | Unit | Qty per Outlet | Unit Price | Brand | Category |
|--------------|----------|---------------|------|----------------|------------|-------|----------|
| Bed Sheet Set | BS-K-300TC | 300TC Egyptian Cotton | set | 3 | 2500 | Welspun | Linen |
| Bath Towel | BT-600GSM | 600 GSM Cotton White | piece | 6 | 450 | Trident | Linen |

**Sheet: Kitchen**

| Product Name | Model No | Specification | Unit | Qty per Outlet | Unit Price | Brand | Category |
|--------------|----------|---------------|------|----------------|------------|-------|----------|
| Work Table | ST-WT-2460 | 24x60" SS304 | piece | 5 | 18000 | Ekco | Equipment |
| Gas Range | CGR-6B | 6 Burner Heavy Duty | piece | 2 | 125000 | Hobart | Equipment |

---

## 🎯 Complete Workflow Example

```bash
# 1. You have: Taj_BOQ.xlsx with sheets (Guest Room, Kitchen, Bar)

# 2. Convert to JSON
python excel_to_brand_json.py "Taj_BOQ.xlsx" "taj_standards.json"

# Output:
# ✅ Converted 3 sheets, 45 products total
# ✅ Saved to: taj_standards.json

# 3. Edit taj_standards.json metadata (optional)

# 4. List brands to find Taj brand ID
python upload_brand_standards_json.py --list

# Output shows:
# ○ Taj Hotels (luxury) - Taj Group
#    Brand ID: 123e4567-e89b-12d3-a456-426614174000

# 5. Upload
python upload_brand_standards_json.py "123e4567-e89b-12d3-a456-426614174000" "taj_standards.json"

# Output:
# ✅ Success! Uploaded standards for 'Taj Hotels'
# 📊 Statistics:
#    • Total sheets: 3
#    • Total products: 45
```

---

## 🧪 Testing

After upload, test in chat:

```
"Generate BOQ for Taj brand with 150 rooms, 2 kitchens, 1 bar"
```

The AI will:
1. Fetch Taj standards from database
2. Multiply: 150 rooms × products_per_room
3. Multiply: 2 kitchens × products_per_kitchen
4. Multiply: 1 bar × products_per_bar
5. Return complete BOQ with total cost

---

## 🔧 Troubleshooting

### Issue: "Column not found"

**Solution:** The script is flexible with column names. It checks for:
- "Product Name", "Item Name", "Product", "Item"
- "Quantity per Outlet", "Qty per Outlet", "Quantity"
- "Unit Price", "Price", "Rate"

Make sure at least these 3 fields exist with similar names.

### Issue: "Brand not found"

**Solution:** Import hotel chains and brands first:
1. Create `hotel_chains.csv`
2. Create `hotel_brands.csv`
3. Import via admin endpoint: `POST /api/v1/admin/hotel_chains/import`

### Issue: "Sheet skipped"

**Reason:** Sheet might be empty or have summary keywords.
Sheets with names like "Summary", "Total", "Index" are auto-skipped.

---

## 📞 Need Help?

1. **List brands:** `python upload_brand_standards_json.py --list`
2. **Create template:** `python upload_brand_standards_json.py --template`
3. **View structure:** Open the generated JSON in any text editor

---

## ✨ What Happens Next?

Once uploaded:
- ✅ Brand standards stored in database
- ✅ AI agents can access the data
- ✅ BOQ generation works via chat
- ✅ API endpoints return standards
- ✅ Ready for new hotel openings!

🎉 **You're all set to generate BOQs automatically!**
