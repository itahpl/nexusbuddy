# Test Taj BOQ via Chat API
# Run this after starting your backend server

$headers = @{
    "Content-Type" = "application/json"
}

$body = @{
    message = "Generate Taj BOQ for 150 rooms, 2 kitchens, 1 bar, 1 restaurant"
} | ConvertTo-Json

Write-Host "🚀 Sending request to chat API..."
Write-Host "Message: Generate Taj BOQ for 150 rooms, 2 kitchens, 1 bar, 1 restaurant"
Write-Host ""

try {
    $response = Invoke-RestMethod -Uri "http://localhost:8000/api/v1/chat" -Method POST -Body $body -Headers $headers
    
    Write-Host "✅ Response received!"
    Write-Host ""
    Write-Host "Message: $($response.message)"
    Write-Host ""
    
    if ($response.data) {
        $data = $response.data
        
        Write-Host "📊 BOQ Data:"
        Write-Host "Brand: $($data.brand_name)"
        Write-Host "Category: $($data.brand_category)"
        Write-Host "Sheets: $($data.summary.total_sheets)"
        Write-Host "Total Items: $($data.summary.total_items)"
        Write-Host "Total Cost: ₹$($data.summary.total_cost)"
        Write-Host ""
        
        Write-Host "📑 Sheets:"
        foreach ($sheet in $data.sheets) {
            $sheetName = if ($sheet.sheet_name) { $sheet.sheet_name } else { $sheet.area_name }
            Write-Host "  - $sheetName`: $($sheet.products.Count) products, Subtotal: ₹$($sheet.subtotal)"
        }
        
        if ($data.excel_export) {
            Write-Host ""
            Write-Host "📊 Excel Export: $($data.excel_export.filename)"
            Write-Host "   Base64 data length: $($data.excel_export.base64.Length) characters"
        }
    }
    
    Write-Host ""
    Write-Host "Full Response:"
    $response | ConvertTo-Json -Depth 10 | Write-Host
    
} catch {
    Write-Host "❌ Error: $($_.Exception.Message)"
    Write-Host "Make sure your backend server is running on http://localhost:8000"
}
