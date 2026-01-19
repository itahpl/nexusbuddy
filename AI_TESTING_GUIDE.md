# AI Conversational System - Test Guide

## ✅ System Status

- **Backend:** Running at `http://localhost:8000`
- **Frontend:** Running at `http://localhost:3000`
- **New Endpoint:** `POST /api/v1/ai/respond`

## 🎯 How to Test

### Step 1: Access the AI Interface

1. Login to your application
2. Click "AI Assistant" in the top navigation (Sparkles icon)
3. Or navigate directly to: `http://localhost:3000/ai`

### Step 2: Try These Queries

#### Product Listing (Grid View)
```
show me room products
list generic products
show me products for kitchen
```
**Expected:** Beautiful grid of product cards with categories

#### Table Data
```
show me product categories
display product categories level 1
```
**Expected:** Clean table view with headers and rows

#### FAQ Section
```
help
show me faq
frequently asked questions
```
**Expected:** Expandable FAQ list with hotel OS&E questions

#### Article/Guide
```
explain PAR levels
what is OS&E
tell me about hotel opening process
```
**Expected:** Full-screen article with rich typography

#### Comparison View
```
compare budget levels
show me budget comparison
```
**Expected:** Side-by-side cards comparing budget/mid/premium

#### BOQ Generation (Existing Flow)
```
create excel boq for 20 rooms and 1 kitchen
generate boq for 50 rooms 2 kitchens 2 bars
```
**Expected:** Triggers existing hotel opening agents, generates Excel

### Step 3: Verify Features

- [ ] No chat bubbles (full-screen rendering)
- [ ] Quick action buttons on welcome screen work
- [ ] Search bar at top is always visible
- [ ] Loading states show "Thinking..."
- [ ] Error messages display clearly
- [ ] Responses render as intended (grid, table, article, etc.)
- [ ] Category filters work in product listings
- [ ] FAQ items expand/collapse
- [ ] Styling matches design (gradients, shadows, hover effects)

## 🔍 Testing Each Intent

### 1. Product Listing Intent

**Queries to try:**
- `show me room products`
- `list generic products in crockery category`
- `show me kitchen products`

**What to check:**
- Products display in grid (4 columns on desktop)
- Each card shows: name, code, description, category, unit
- Hover effects work
- Category breakdown shows at bottom
- Filter badge appears when category is specified

### 2. Table Data Intent

**Queries to try:**
- `show me product categories`
- `display categories`

**What to check:**
- Table has clear headers
- Rows are readable
- Hover highlights rows
- Export buttons appear at bottom

### 3. FAQ Intent

**Queries to try:**
- `help`
- `show me faq`
- `frequently asked questions`

**What to check:**
- FAQs are clickable
- Answers expand/collapse smoothly
- Icon rotates when expanded
- "Still have questions?" section at bottom

### 4. Article Intent

**Queries to try:**
- `explain PAR levels`
- `what is OS&E`
- `guide to hotel openings`

**What to check:**
- Full-width article layout
- Proper typography (headings, paragraphs)
- Reading time estimate shown
- Related actions at bottom

### 5. Comparison Intent

**Queries to try:**
- `compare budget levels`
- `show me comparison`

**What to check:**
- 3 columns side-by-side
- Middle column highlighted (MOST POPULAR badge)
- Features listed with checkmarks
- Price ranges shown
- CTA buttons styled differently

### 6. Text Response (Fallback)

**Queries to try:**
- `hello`
- `how are you`
- `what can you do`

**What to check:**
- Simple text display in white card
- Clean typography
- Centered on page

## 🐛 Common Issues & Fixes

### Issue: "Data agent could not determine what to list"
**Fix:** This is the OLD chat endpoint. Make sure you're using the NEW `/ai` route, not `/chat`

### Issue: Blank screen after query
**Fix:** Check browser console for errors. Verify token is present in localStorage.

### Issue: Products show "No products found"
**Fix:** 
1. Verify generic_products table has data
2. Try query without filter first: `show me generic products`
3. Check category names in your database match query keywords

### Issue: BOQ generation doesn't work
**Fix:** This still uses existing hotel opening agents. Query like: `create excel boq for 20 rooms and 1 kitchen`

### Issue: 401 Unauthorized
**Fix:** Login again. Token may have expired.

## 📊 API Testing (Postman/cURL)

```bash
# Get auth token first
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}'

# Test AI endpoint
curl -X POST http://localhost:8000/api/v1/ai/respond \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{"query":"show me room products"}'
```

Expected response:
```json
{
  "intent": "product_listing",
  "title": "Room Products",
  "data": {
    "products": [...],
    "total": 25,
    "filter": "room"
  },
  "metadata": {...}
}
```

## 🎨 UI/UX Checklist

- [ ] Welcome screen looks inviting
- [ ] Quick action cards are clickable
- [ ] Search bar is prominent and easy to use
- [ ] Loading states are smooth
- [ ] Error messages are friendly
- [ ] Gradients and colors match intent type:
  - Blue/Purple: Products
  - Green/Teal: FAQ
  - Amber/Orange: Articles
  - Indigo/Blue: Tables
  - Purple/Pink: Comparisons
- [ ] Responsive on mobile (test by resizing browser)
- [ ] Icons display correctly (lucide-react)
- [ ] Transitions are smooth (300ms)
- [ ] Hover effects work everywhere

## 🚀 What's Different from Traditional Chat

| Traditional Chat | AI Conversational |
|-----------------|-------------------|
| Chat bubbles | Full-screen components |
| Conversation history | Single-response focus |
| Scrolling messages | Immersive layouts |
| Plain text/markdown | Rich UI (grids, tables, cards) |
| Fixed layout | Dynamic per intent |

## 💡 Tips for Best Results

1. **Be specific:** "show me room products" works better than "products"
2. **Use keywords:** The system looks for words like "show", "list", "explain", "compare"
3. **Try quick actions:** Click the preset buttons on welcome screen
4. **Explore intents:** Each intent type has a unique visual style
5. **Test with real data:** Import your products first for best demo

## ✨ Success Criteria

Your implementation is working correctly if:

1. ✅ You can access `/ai` route
2. ✅ Welcome screen shows with 4 quick action cards
3. ✅ Typing a query and pressing "Ask" sends request
4. ✅ Loading spinner appears during request
5. ✅ Response renders as full-screen component (not chat bubble)
6. ✅ Each intent type looks visually distinct
7. ✅ Error handling works (try with no token)
8. ✅ Multiple queries work in sequence
9. ✅ Navigation back to welcome screen works
10. ✅ All UI elements are styled and interactive

## 📝 Next Steps

Once basic testing is complete:

1. Populate more products in database
2. Test with different user roles
3. Add custom intents for your use case
4. Enhance LLM prompts for better article generation
5. Add export functionality to table view
6. Implement response sharing
7. Add voice input support
8. Create mobile-optimized version

---

**Ready to test!** Open `http://localhost:3000/ai` and start asking questions! 🚀
