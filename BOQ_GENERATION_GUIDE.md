# Brand BOQ Generation - User Guide

## 🎯 How It Works

When you upload brand standards (past BOQ data), the system stores ALL the sheet names exactly as they are in your Excel file. Each sheet becomes a separate area in the BOQ.

### Example: Taj Brand Standards

If your Taj BOQ Excel has these sheets:
```
- Deluxe Room
- Premium Suite  
- Main Kitchen
- Specialty Kitchen
- Lobby Bar
- Rooftop Bar
- Fine Dining Restaurant
- Coffee Shop
- Spa & Wellness
- Gym
- Swimming Pool
```

All these will be preserved! The system generates BOQ with the exact same structure.

---

## 💬 Using in Chat

### Basic Query
```
"Generate BOQ for Taj brand with 150 rooms, 2 kitchens, 1 bar"
```

**What happens:**
1. System finds Taj brand in database
2. Fetches brand standards (your uploaded BOQ)
3. For each sheet:
   - If sheet name contains "room" → multiplies by 150
   - If sheet name contains "kitchen" → multiplies by 2
   - If sheet name contains "bar" → multiplies by 1
   - Other areas → uses default (1)
4. Returns BOQ with all sheets as tabs
5. Shows summary with total cost

### With Excel Export
```
"Generate Taj BOQ for 200 rooms, 3 kitchens, 2 bars - export to Excel"
```

**Response includes:**
- Complete BOQ data (JSON)
- Excel file with:
  - Summary sheet (first tab)
  - All area sheets (as tabs)
  - Each tab has products table
  - Formatted with colors, borders

---

## 📊 Response Structure

### JSON Response
```json
{
  "brand_name": "Taj Hotels",
  "brand_category": "luxury",
  "chain_name": "Taj Group",
  "outlets": {
    "rooms": 150,
    "kitchens": 2,
    "bars": 1
  },
  "sheets": [
    {
      "area_name": "Deluxe Room",
      "area_code": "DELUXE_ROOM",
      "outlet_count": 150,
      "products": [
        {
          "product_name": "Bed Sheet Set",
          "model_no": "BS-K-300TC",
          "specification": "300TC Egyptian Cotton",
          "brand": "Welspun",
          "category": "Linen",
          "unit": "set",
          "quantity_per_outlet": 3,
          "total_quantity": 450,
          "unit_price": 2500,
          "total_price": 1125000
        },
        // ... more products
      ],
      "subtotal": 15750000
    },
    {
      "area_name": "Main Kitchen",
      "outlet_count": 2,
      "products": [...],
      "subtotal": 850000
    },
    // ... all other sheets
  ],
  "summary": {
    "total_cost": 45250000,
    "total_items": 234,
    "total_sheets": 11,
    "sheet_names": [
      "Deluxe Room",
      "Premium Suite",
      "Main Kitchen",
      "Lobby Bar",
      "Fine Dining Restaurant",
      ...
    ]
  },
  "excel_export": {
    "filename": "Taj_Hotels_BOQ.xlsx",
    "base64_data": "UEsDBBQABg...",
    "sheet_names": ["Summary", "Deluxe Room", "Main Kitchen", ...]
  }
}
```

---

## 🎨 Frontend Display

### Tab-Based UI (Recommended)

```jsx
<Tabs>
  <Tab label="Summary">
    <SummaryView data={boq.summary} />
  </Tab>
  
  {boq.sheets.map(sheet => (
    <Tab key={sheet.area_name} label={sheet.area_name}>
      <ProductTable products={sheet.products} />
    </Tab>
  ))}
</Tabs>
```

### Features to Implement

1. **Summary Tab**
   - Show outlet configuration
   - Area-wise cost breakdown
   - Grand total
   - Export button

2. **Area Tabs**
   - Product table (name, model, spec, qty, price)
   - Subtotal for the area
   - Search/filter products
   - Export this area

3. **Excel Download**
   ```javascript
   const downloadExcel = () => {
     const base64 = boq.excel_export.base64_data;
     const blob = base64toBlob(base64);
     const url = URL.createObjectURL(blob);
     const a = document.createElement('a');
     a.href = url;
     a.download = boq.excel_export.filename;
     a.click();
   };
   ```

---

## 🔧 Area Name Matching

The system intelligently matches sheet names to outlet counts:

### Automatic Detection

| Sheet Name Contains | Maps To | Example |
|---------------------|---------|---------|
| "room", "bedroom" | `rooms` count | "Deluxe Room" → 150 rooms |
| "kitchen" | `kitchens` count | "Main Kitchen" → 2 kitchens |
| "bar" | `bars` count | "Lobby Bar" → 1 bar |
| "restaurant", "dining" | `restaurants` count | "Fine Dining" → 2 restaurants |
| "spa", "wellness" | `spa` count | "Spa & Wellness" → 1 |
| "gym", "fitness" | `gym` count | "Gym" → 1 |
| "pool", "swimming" | `pool` count | "Swimming Pool" → 1 |
| "lobby", "reception" | Always 1 | "Lobby" → 1 |
| "cafe", "coffee" | `cafes` count | "Coffee Shop" → cafes count |

### Default Behavior

If no matching outlet count found → defaults to 1
- Good for unique areas like "Conference Room", "Library", etc.

---

## 📝 Example Workflows

### Workflow 1: Quick BOQ
```
User: "Generate Taj BOQ for 150 rooms"

AI: 
✅ Generated BOQ for Taj Hotels (luxury)
💰 Total: ₹45,250,000
📊 11 areas, 234 products

[Shows tabs for all 11 areas]
```

### Workflow 2: Detailed Configuration
```
User: "Create BOQ for Marriott with:
- 200 deluxe rooms
- 50 suites  
- 3 kitchens
- 2 bars
- 2 restaurants
- spa and gym
Export to Excel"

AI:
✅ Generated BOQ for Marriott Hotels
💰 Total: ₹67,850,000
📊 15 areas, 356 products
📥 Excel ready: Marriott_Hotels_BOQ.xlsx

[Download button + tabs for all areas]
```

### Workflow 3: Compare Brands
```
User: "Compare Taj vs Marriott for 150 rooms"

AI generates both BOQs and shows comparison
```

---

## 🚀 Benefits

### 1. **Flexibility**
- Any sheet structure works
- No predefined templates
- Brand-specific areas preserved

### 2. **Accuracy**
- Uses actual past data
- Brand-specific specifications
- Real prices and quantities

### 3. **Speed**
- Generate 150-room BOQ in seconds
- All calculations automatic
- Excel export instant

### 4. **Scalability**
- Add unlimited brands
- Any number of areas
- Any number of products

---

## 💡 Tips

1. **Organize Excel Sheets Well**
   - Use clear names: "Deluxe Room" not "Sheet1"
   - One area per sheet
   - Consistent naming across brands

2. **Specify Outlet Counts Clearly**
   - "150 rooms" ✅
   - "one hundred fifty" ❌
   - "2 kitchens" ✅

3. **Request Excel When Needed**
   - Add "export" or "excel" to query
   - Download button appears in response

4. **Update Standards Regularly**
   - Re-upload when prices change
   - Add new products
   - Update specifications

---

## 🎯 Next Steps for Frontend

1. **Implement Tabs Component**
   - Material-UI Tabs
   - Or custom tab component
   - Summary + area tabs

2. **Product Table Component**
   - Sortable columns
   - Search/filter
   - Export individual area

3. **Excel Download**
   - Base64 decode
   - Trigger download
   - Show filename

4. **Summary Dashboard**
   - Outlet configuration
   - Cost breakdown chart
   - Area-wise comparison

Ready to display beautiful BOQs! 🎨
