# BOQ Testing Quick Reference

## Quick Start

```powershell
# Terminal 1 - Backend
cd D:\AI\nexus-buddy-backend
python main.py

# Terminal 2 - Frontend
cd D:\AI\nexus-buddy-frontend
npm run dev
```

## Test Queries

### 1. Basic BOQ Generation
```
create boq for Taj hotel brand for 100 rooms
```
**Expected Result**:
- ✅ BOQ displays in 2-3 seconds (fast!)
- ✅ Multiple tabs shown (Guest Room, Bathroom, etc.)
- ✅ "Generate Excel" button visible (top-right)
- ✅ Product images displayed in each tab

### 2. Complex BOQ
```
generate Taj brand BOQ for hotel with 150 rooms, 2 restaurants, 1 bar, 1 spa
```
**Expected Result**:
- ✅ More tabs displayed (F&B outlets, Spa, etc.)
- ✅ Higher total cost
- ✅ More products listed

### 3. Different Brand
```
create Marriott brand BOQ for 80 rooms
```

## UI Testing Checklist

### ✅ BOQ Display
- [ ] Tabs show area names (Guest Room, Bathroom, Kitchen, etc.)
- [ ] Each tab shows product count
- [ ] Summary stats show: Total Sheets, Total Items, Total Cost
- [ ] Outlet configuration displayed (e.g., "100 rooms")

### ✅ Product Table
- [ ] Product images load correctly
- [ ] Product names, brands, specs visible
- [ ] Quantities and prices calculated correctly
- [ ] "Alt" button visible in Actions column

### ✅ Excel Generation
- [ ] Click "Generate Excel" button
- [ ] Button changes to "Generating..." with spinner
- [ ] Excel downloads after 3-10 seconds
- [ ] Open Excel and verify:
  - [ ] Multiple sheets (Summary + area sheets)
  - [ ] Images centered in cells with padding
  - [ ] Formulas working (Line Total, GST)
  - [ ] Currency formatting correct (₹)

### ✅ Product Recommendations
- [ ] Click "Alt" button on any product
- [ ] Modal opens with recommendations
- [ ] Product images load in modal
- [ ] Prices, brands, specs displayed
- [ ] Click "Select This" on alternative product
- [ ] Alert confirmation shown
- [ ] Modal closes

## Browser Console Checks

Open Chrome DevTools (F12) → Console tab:

```javascript
// Should see these logs:
"BOQSheetsDisplay - Full data:" {brand_name, sheets, ...}
"BOQSheetsDisplay - excel_available: true"

// When clicking "Alt" button:
"Fetching product recommendations for: <generic_product_id>"

// When clicking "Generate Excel":
"Generating Excel for BOQ..."
"Excel generated successfully, downloading..."
```

## Backend Logs Checks

In terminal running `python main.py`, look for:

```
INFO     Handling brand BOQ query
INFO     Generated BOQ for 'Taj' hotel opening
INFO     Returning brand BOQ response has_boq_file=False excel_available=True

# When clicking "Generate Excel":
INFO     On-demand Excel generation requested
INFO     Excel BOQ generated successfully base64_length=<size>
```

## Network Tab Checks

F12 → Network tab:

### Initial BOQ Request:
```
POST /api/v1/ai/respond
Status: 200
Response time: 2-3 seconds
Response: { intent: "brand_boq", data: { excel_available: true, ... } }
```

### Excel Generation:
```
POST /api/v1/ai/generate-boq-excel
Status: 200
Response time: 5-15 seconds (with images)
Response: { filename: "Taj_BOQ.xlsx", base64_data: "...", ... }
```

### Product Recommendations:
```
GET /api/v1/ai/product-recommendations/{uuid}
Status: 200
Response time: < 1 second
Response: { generic_product: {...}, recommendations: [...] }
```

## Common Issues & Fixes

### ❌ Button Not Showing
**Symptom**: No "Generate Excel" button visible

**Check**:
```javascript
// In console:
console.log(data.excel_available)  // Should be true
```

**Fix**: Ensure backend is returning `excel_available: true`

### ❌ Excel Generation Hangs
**Symptom**: Button stuck on "Generating..."

**Check**:
- Backend terminal for errors
- Network tab for failed request
- Image server accessible: http://223.184.0.243:5000

**Fix**: 
- Check if image server is running
- Images will show "Image N/A" if unavailable (Excel still generates)

### ❌ No Recommendations
**Symptom**: Modal shows "No alternative products found"

**Check**:
```sql
SELECT * FROM products 
WHERE generic_product_id = '<uuid>'
AND is_active = true;
```

**Fix**: Ensure products table has `generic_product_id` populated

### ❌ Images Not Centered in Excel
**Symptom**: Images appear in wrong position

**Check**: openpyxl version
```powershell
pip show openpyxl
# Should be >= 3.0
```

**Fix**:
```powershell
pip install --upgrade openpyxl
```

## Performance Benchmarks

| Operation | Expected Time | Status |
|-----------|---------------|--------|
| BOQ Display | 2-3 seconds | ⚡ Fast |
| Excel Generation | 5-15 seconds | ✅ Normal |
| Recommendations | < 1 second | ⚡ Fast |
| Tab Switching | Instant | ⚡ Fast |

## Image URLs

Products images are fetched from:
```
http://223.184.0.243:5000/products1/images/{model_no}
```

**Test manually**:
```
http://223.184.0.243:5000/products1/images/BT001
http://223.184.0.243:5000/products1/images/TOWEL-001
```

## Success Indicators

### ✅ Everything Working:
- BOQ displays quickly (< 3 seconds)
- Product images load in web UI
- "Generate Excel" button present and functional
- Excel downloads with centered images
- "Alt" buttons work on all products
- Recommendations load in modal
- Product replacement works (alert shown)

### ⚠️ Partial Success:
- BOQ displays but some images fail → Image server issue
- Excel generates but images missing → Image URLs incorrect
- No recommendations → Database missing `generic_product_id` links

### ❌ Not Working:
- BOQ takes > 10 seconds → Backend performance issue
- No "Generate Excel" button → Frontend not receiving `excel_available` flag
- Excel generation fails → openpyxl or image processing error

## Database Queries for Testing

### Check Generic Products:
```sql
SELECT COUNT(*) FROM generic_products WHERE is_active = true;
```

### Check Product Links:
```sql
SELECT 
  gp.product_name,
  COUNT(p.product_id) as variant_count
FROM generic_products gp
LEFT JOIN products p ON p.generic_product_id = gp.generic_product_id
WHERE p.is_active = true
GROUP BY gp.product_name
ORDER BY variant_count DESC
LIMIT 10;
```

### Check Brand Standards:
```sql
SELECT brand_name, brand_category 
FROM hotel_brands 
WHERE standards IS NOT NULL;
```

## Support

If issues persist:
1. Capture backend logs (terminal output)
2. Capture frontend console logs (F12 → Console)
3. Capture Network tab (F12 → Network) showing API requests
4. Take screenshots of UI

Share these for debugging assistance.
