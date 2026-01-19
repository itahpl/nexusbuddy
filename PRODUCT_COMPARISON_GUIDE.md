# Product Comparison Feature - User Guide

## ✨ How to Use the Advanced Product Comparison

The new ComparisonView allows you to compare products side-by-side with auto-recommendations and interactive features.

---

## 🎯 Example Prompts to Try

### General Product Comparisons
```
compare products
show me product comparison
compare top products
which products can I compare?
```

### Category-Specific Comparisons
```
compare towels
compare bathroom products
compare furniture items
compare room linen
compare mattresses
compare chairs
compare pillows
compare curtains
compare kitchen items
compare crockery
```

### Specific Comparison Requests
```
show me a comparison table for towels
compare different brands of mattresses
which is better: product comparison
side by side comparison of furniture
```

---

## 🚀 Features You'll Get

### 1. **Auto-Load Comparison**
- When you use any prompt above, products automatically load in comparison table
- Shows first 3 products by default
- Smart sorting by rating and price

### 2. **Add More Products**
- Click **"Add Product"** button
- Search by name, brand, or category
- Click any product to add to comparison (up to 4 total)

### 3. **Smart Recommendations** 🎯
- When you have only **1 product selected**, the system automatically shows:
  - **3 recommended alternatives**
  - From **different brands**
  - In the **same category**
- One-click to add recommendations to comparison

### 4. **Interactive Comparison Table**
- Side-by-side attribute comparison
- All specifications displayed
- Features shown with checkmarks
- Remove products with X button
- Sticky headers for easy scrolling

### 5. **Comparison Attributes**
Auto-displays:
- Brand
- Price Range
- Category
- Features (with checkmarks)
- All specifications from database
- Warranty periods
- Lead times
- Model numbers
- Ratings

---

## 📊 Data Structure

The backend returns products in this format:
```json
{
  "intent": "comparison_view",
  "title": "Compare Towels",
  "data": {
    "items": [
      {
        "id": "123",
        "name": "Luxury Bath Towel",
        "brand": "Premier Linens",
        "category": "Bathroom",
        "price_range": "USD 25.00",
        "features": [
          "100% Cotton",
          "Ultra Absorbent",
          "24 months warranty",
          "Delivery in 14 days"
        ],
        "specifications": {
          "Material": "100% Cotton",
          "Size": "70x140 cm",
          "Weight": "600 GSM",
          "Warranty": "24 months",
          "Rating": "4.8/5.0"
        }
      }
    ]
  }
}
```

---

## 🎨 UI Elements

### Header Section
- Title: "Product Comparison" or category-specific
- Subtitle: "Compare products side-by-side to make the best decision"

### Action Bar
- **Add Product** button (purple gradient)
- Product counter: "X of 4 products selected"
- **Clear All** button (shows when products selected)

### Search Panel (when "Add Product" clicked)
- Search input with filtering
- Grid of available products
- Click to add to comparison

### Auto-Recommendations Section
- Appears when 1 product selected
- Shows 3 alternative products
- Labeled "Recommended Alternatives from Other Brands"
- Green "Recommended" badge

### Comparison Table
- Sticky first column and header
- Dynamic attributes based on products
- Features displayed as bullet lists with checkmarks
- Action buttons: "Select This" and "View Details"
- Remove button (X) in each column header

### Empty State
- Large icon placeholder
- "No Products to Compare" message
- **Get Started** button

### AI Assistant Section
- Help banner at bottom
- "Get AI Recommendation" button
- Offers personalized guidance

---

## 💡 Tips

1. **Start Simple**: Try "compare products" to see everything available
2. **Be Specific**: Use category names like "compare towels" for focused results
3. **Use Recommendations**: When comparing 1 product, check the auto-recommendations
4. **Mix & Match**: Add products from different categories to see what works best
5. **Clear Often**: Use "Clear All" to start fresh comparisons

---

## 🔧 Technical Details

### Triggers
The comparison view is triggered when your query contains:
- Keywords: `compare`, `comparison`, `vs`, `versus`, `side by side`
- Combined with product terms: `chair`, `table`, `towel`, `mattress`, etc.

### Backend Agent
- **ProductCatalogAgent** handles comparison requests
- Action: `compare_products`
- Fetches top 10-15 products based on rating and price
- Returns structured JSON for ComparisonView component

### Frontend Component
- **ComparisonView.jsx** renders the comparison interface
- **AIRenderer.jsx** routes `comparison_view` intent to ComparisonView
- Full React state management for interactive features

---

## 🐛 Troubleshooting

**No products showing?**
- Try "compare products" without category first
- Check if database has products with ratings and prices

**Recommendations not appearing?**
- Ensure you have exactly 1 product selected
- Check that products from different brands exist in same category

**Search not working?**
- Click "Add Product" button first
- Type product name, brand, or category
- Products already in comparison won't show in search

---

## 🎉 Example Workflow

1. **Start**: Say "compare mattresses"
2. **View**: See 3 mattresses auto-loaded in comparison table
3. **Refine**: Remove one mattress by clicking X
4. **Discover**: See 3 recommended alternative mattresses appear
5. **Add**: Click a recommendation to add it
6. **Compare**: View all attributes side-by-side
7. **Decide**: Click "Select This" on your chosen product

---

**Enjoy comparing products with ease! 🚀**
