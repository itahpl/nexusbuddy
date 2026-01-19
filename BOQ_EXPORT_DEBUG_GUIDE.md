# BOQ Export Debug Guide

## Issue Summary
User reported that the BOQ Excel download button is not appearing when generating brand BOQ.

## What I Found

### 1. **Backend Flow is Correct** ✅
The backend code is properly structured:

- **BrandStandardsBOQAgent** (`app/agents/brand_standards_agent.py`):
  - Generates BOQ data from brand standards
  - Calls `BrandBOQExcelExportAgent` to create Excel file
  - Returns data with `boq_file` field containing base64-encoded Excel

- **BrandBOQExcelExportAgent** (`app/agents/boq_excel_export_agent.py`):
  - Creates Excel workbook with multiple sheets (one per area)
  - Fetches product images from `http://223.184.0.243:5000/products1/images/{model_no}`
  - Embeds images in Excel (column C)
  - Returns base64-encoded file

- **AI Endpoint** (`app/api/v1/endpoints/ai.py`):
  - Returns response with `intent="brand_boq"`
  - Includes full `data` object with `boq_file` field

### 2. **Frontend Flow is Correct** ✅
The frontend code is also properly structured:

- **AIRenderer.jsx**: 
  - Routes `brand_boq` intent to `BOQSheetsDisplay` component
  - Also detects BOQ by checking for `data.sheets` array

- **BOQSheetsDisplay.jsx**:
  - Checks for `boq_file` prop
  - Shows "Download Excel" button when `boq_file` exists
  - Handles base64 decoding and file download

## Debug Logging Added

I've added comprehensive logging to help diagnose the issue:

### Backend Logging
1. **boq_excel_export_agent.py** - Logs when Excel is successfully generated:
   ```python
   logger.info(
       "Excel BOQ generated successfully",
       filename=filename,
       base64_length=len(encoded),
       total_sheets=len(boq_data.get("sheets", [])),
       grand_total=grand_total
   )
   ```

2. **brand_standards_agent.py** - Logs Excel export process:
   ```python
   logger.info("Generating Excel export for brand BOQ", brand_name=brand_name)
   # ... after export ...
   logger.info(
       "Excel export successful",
       has_base64=bool(excel_data and excel_data.get('base64_data')),
       filename=excel_data.get('filename') if excel_data else None
   )
   ```

3. **ai.py** - Logs response structure:
   ```python
   logger.info(
       "Returning brand BOQ response",
       has_sheets=True,
       num_sheets=len(data.get("sheets", [])),
       has_boq_file=bool(data.get("boq_file")),
       has_base64=bool(data.get("boq_file", {}).get("base64_data")),
       boq_file_keys=list(data.get("boq_file", {}).keys())
   )
   ```

### Frontend Logging
1. **BOQSheetsDisplay.jsx** - Logs received data:
   ```javascript
   console.log('BOQSheetsDisplay - Full data:', data);
   console.log('BOQSheetsDisplay - boq_file:', data?.boq_file);
   console.log('BOQSheetsDisplay - Has base64_data:', !!data?.boq_file?.base64_data);
   ```

2. **AIRenderer.jsx** - Logs BOQ responses:
   ```javascript
   console.log('AIRenderer - BOQ Response detected');
   console.log('AIRenderer - Has boq_file:', !!data?.boq_file);
   console.log('AIRenderer - boq_file structure:', data?.boq_file);
   ```

## Testing Instructions

### 1. Start Backend Server
```powershell
cd D:\AI\nexus-buddy-backend
python main.py
```

### 2. Start Frontend Dev Server
```powershell
cd D:\AI\nexus-buddy-frontend
npm run dev
```

### 3. Test BOQ Generation

Navigate to the AI chat interface and try a query like:
```
create boq for Taj hotel brand for 100 rooms
```

Or:
```
generate Taj brand BOQ for hotel with 150 rooms, 2 restaurants, 1 bar
```

### 4. Check Logs

#### Backend Logs (Terminal running main.py):
Look for these log messages:
- ✅ "Generating Excel export for brand BOQ"
- ✅ "Excel BOQ generated successfully" (with base64_length)
- ✅ "Excel export successful"
- ✅ "Returning brand BOQ response" (with has_base64=True)

#### Frontend Logs (Browser Console - F12):
Look for these console messages:
- ✅ "AIRenderer - BOQ Response detected"
- ✅ "AIRenderer - Has boq_file: true"
- ✅ "BOQSheetsDisplay - Has base64_data: true"

### 5. Visual Check
You should see:
- ✅ BOQ sheets displayed in tabs
- ✅ **"Download Excel" button in the top-right corner** (green button with download icon)
- ✅ Clicking button should download Excel file

## Potential Issues & Solutions

### Issue 1: Missing Dependency (et_xmlfile)
**Symptom**: Error when running tests - "ModuleNotFoundError: No module named 'et_xmlfile'"

**Solution**:
```powershell
cd D:\AI\nexus-buddy-backend
pip install et-xmlfile
```

### Issue 2: Button Not Showing
**Possible Causes**:
1. **`boq_file` field is missing/null** - Check backend logs to see if Excel export succeeded
2. **Frontend not receiving data** - Check browser console for data structure
3. **Wrong intent returned** - Should be `intent="brand_boq"`, check AIRenderer logs

### Issue 3: Images Not Loading in Excel
The agent fetches images from: `http://223.184.0.243:5000/products1/images/{model_no}`

**Check**:
- Is the image server accessible?
- Are product `model_no` values correct?
- Network connectivity to 223.184.0.243

**Note**: If images fail to load, the Excel will still be generated with "Image N/A" text instead.

## Code Structure Summary

### Response Flow:
```
User Query 
  → AI Endpoint (ai.py::_handle_brand_boq)
    → AgentOrchestrator
      → BrandStandardsBOQAgent.execute()
        → Generate BOQ data from standards
        → BrandBOQExcelExportAgent.execute()
          → Create Excel with images
          → Return base64-encoded file
        → Return data with boq_file field
      → Return to AI endpoint
    → Return AIResponse with intent="brand_boq"
  → Frontend receives response
    → AIRenderer routes to BOQSheetsDisplay
      → Shows tabs with product listings
      → Shows "Download Excel" button (if boq_file exists)
```

### Data Structure:
```javascript
{
  intent: "brand_boq",
  title: "Taj BOQ Generated",
  data: {
    brand_name: "Taj",
    brand_category: "Luxury",
    chain_name: "IHCL",
    outlets: { rooms: 100 },
    sheets: [
      {
        sheet_name: "Guest Room",
        outlet_count: 100,
        subtotal: 50000,
        products: [...]
      },
      // ... more sheets
    ],
    summary: {
      total_cost: 500000,
      total_items: 150,
      total_sheets: 5
    },
    boq_file: {  // ← THIS IS WHAT SHOWS THE BUTTON
      filename: "Taj_BOQ.xlsx",
      content_type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
      base64_data: "UEsDBBQABg...", // Base64 encoded Excel file
      grand_total: 500000,
      total_sheets: 5
    }
  }
}
```

## Next Steps

1. **Test with actual query** - Use the testing instructions above
2. **Check logs** - Verify all log messages appear as expected
3. **Verify button** - Confirm "Download Excel" button is visible
4. **Test download** - Click button and verify Excel file downloads
5. **Open Excel** - Confirm it has multiple sheets with images

If the button still doesn't appear after testing, check:
- Browser console for errors
- Backend logs for Excel generation errors
- Network tab (F12) to see the actual API response structure

## Files Modified

1. `d:\AI\nexus-buddy-backend\app\agents\boq_excel_export_agent.py` - Added logging
2. `d:\AI\nexus-buddy-backend\app\agents\brand_standards_agent.py` - Added logging
3. `d:\AI\nexus-buddy-backend\app\api\v1\endpoints\ai.py` - Added logging
4. `d:\AI\nexus-buddy-frontend\src\components\ai\BOQSheetsDisplay.jsx` - Added console logging
5. `d:\AI\nexus-buddy-frontend\src\components\ai\AIRenderer.jsx` - Added console logging

## Contact & Support

If issues persist after testing:
1. Capture backend logs (from terminal)
2. Capture frontend console logs (F12 → Console tab)
3. Capture Network tab showing the API response
4. Share screenshots of the UI (showing whether button appears)

This will help diagnose whether the issue is:
- Backend not generating Excel
- Backend generating but not returning correct structure
- Frontend not receiving the data
- Frontend receiving but not rendering the button
