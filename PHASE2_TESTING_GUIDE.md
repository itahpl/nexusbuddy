# Phase 2 Testing Guide 🧪

Quick testing checklist to verify the conversational BOQ frontend implementation.

---

## 1. Component Import Test

**Goal:** Verify all components can be imported without errors.

```bash
cd nexus-buddy-frontend
npm run dev
```

**Expected:** Dev server starts without compilation errors.

**Check browser console:** Should be no import errors.

---

## 2. Welcome Screen Test

**User Action:** Type in chat: `"create boq for new hotel"`

**Expected Response:**
- Backend detects `conversational_boq` intent
- AIRenderer routes to ConversationalBOQ
- Welcome screen displays with:
  - NEXUS title and tagline
  - 6-chapter outline
  - "Let's Begin! 🚀" button

**Visual Checks:**
- ✅ Gradient header (emerald to teal)
- ✅ Sparkles icon
- ✅ Blue info box with bullet points
- ✅ Chapter list (1️⃣ to 6️⃣)

---

## 3. Question Flow Test

**Chapter 1: Hotel DNA**

**Q1 - Hotel Type:**
```
Expected: Grid of 4-6 options (Resort, Business Hotel, etc.)
Action: Click "Resort"
Result: Auto-submits, moves to next question
```

**Q2 - Star Rating:**
```
Expected: Buttons with ⭐ icons (3-Star, 4-Star, 5-Star)
Action: Click "5-Star"
Result: Shows acknowledgment message in blue box
```

**Q3 - Brand Affiliation:**
```
Expected: Searchable dropdown with search icon
Action: Type "Taj" → Select "Taj Hotels"
Result: Brand selected, moves to location
```

**Q4 - Location:**
```
Expected: Text input with placeholder
Action: Type "Mumbai, India"
Result: Location stored
```

**Visual Checks:**
- ✅ ProgressBar shows Chapter 1 highlighted
- ✅ CollectedDataSidebar updates with each answer
- ✅ Back button enabled after Q1
- ✅ Help text (?) button shows tooltip

---

## 4. Progress Tracking Test

**During Chapter 1:**
```
Progress: 0% → 5% → 10% → 15%
Completed Chapters: 0
Current Chapter: "hotel_dna" (highlighted in emerald)
```

**Visual Checks:**
- ✅ Progress bar animates smoothly
- ✅ Chapter icons show status:
  - Completed: Green ✓
  - Current: Emerald circle with pulse
  - Pending: Gray outline
- ✅ Percentage updates in top-right

---

## 5. Number Input Test

**Q5 - Total Rooms:**
```
Expected: Number input with monospace font
Action 1: Type "150" → Submit
Result: Stores 150

Action 2: Type "100-150" → Submit
Result: Backend extracts midpoint (125)
```

**Visual Checks:**
- ✅ Helper text: "You can enter a range..."
- ✅ Monospace font for numbers
- ✅ Continue button enables when value entered

---

## 6. Multiple Choice Test

**Q6 - Room Types:**
```
Expected: Checkbox-style buttons
Action: Select "Deluxe", "Suite", "Presidential"
Result: 3 items checked
```

**Visual Checks:**
- ✅ Multiple selections possible
- ✅ Check marks appear in circles
- ✅ Submit button shows count: "Continue (3 selected)"
- ✅ Button disabled until at least 1 selected

---

## 7. Sidebar Test

**Collected Data Display:**
```
After Chapter 1 complete:
- Hotel DNA section shows:
  - Hotel Type: Resort
  - Star Rating: 5★
  - Brand: Taj Hotels
  - Location: Mumbai, India
```

**Visual Checks:**
- ✅ Data appears in real-time
- ✅ Icons displayed (🏨 ⭐ 💼 📍)
- ✅ Progress card shows percentage
- ✅ Sidebar stays sticky on scroll

---

## 8. Back Navigation Test

**Action:** Click "Back" button

**Expected:**
- Returns to previous question
- Previous answer pre-filled/selected
- Progress bar updates backward
- Sidebar data persists

**Visual Checks:**
- ✅ Smooth transition
- ✅ State preserved
- ✅ Can edit previous answer

---

## 9. Review Screen Test

**After Chapter 6 complete:**

**Expected UI:**
- Large "Let's Review Everything" header
- 4 color-coded sections:
  1. Hotel DNA (emerald border)
  2. Scale & Capacity (blue border)
  3. F&B Story (orange border)
  4. Budget & Positioning (purple border)
- "What happens next?" blue box
- 2 buttons: "Edit Details" | "Generate BOQ"

**Visual Checks:**
- ✅ All collected data displayed in grid
- ✅ Data cards have white background
- ✅ Section headers with icons
- ✅ Generate BOQ button gradient (emerald-teal)

**Action:** Click "Generate BOQ"

**Expected:**
- Button shows "Generating..." with spinner
- API call to backend
- BOQ generation starts (30-60 seconds)

---

## 10. Final BOQ Test

**After BOQ Generated:**

**Expected UI:**
- Success header: "Your BOQ is Ready! 🎉"
- 4 metric cards:
  - Products: 150
  - Total Quantity: 2,500
  - Estimated Budget: $500,000
  - Categories: 12
- Download Excel button (emerald gradient)
- Revise Details button (gray outline)
- BOQ Breakdown section with expandable categories

**Visual Checks:**
- ✅ Metric cards display correctly
- ✅ Categories collapsed by default
- ✅ Click category → Expands with products table
- ✅ Product table shows:
  - Product name
  - PAR level (green badge)
  - Quantity
  - Explanation (with ✨ icon)

**Action:** Click "Download Excel BOQ"

**Expected:**
- Opens download URL in new tab
- Excel file downloads
- Filename: `BOQ_TajMumbai_Resort_5Star_YYYYMMDD.xlsx`

---

## 11. Responsive Design Test

**Desktop (1920x1080):**
```
Layout: 2-column (content + sidebar)
ProgressBar: Full width at top
QuestionCard: Max 800px width
Sidebar: 300px width, sticky
```

**Tablet (768x1024):**
```
Layout: 2-column (narrower margins)
ProgressBar: Smaller font
Options: Still 2-column grid
Sidebar: Still visible
```

**Mobile (375x667):**
```
Layout: Single column (sidebar below content)
ProgressBar: Compact with icons only
Options: Full-width single column
Sidebar: Collapsible or bottom sheet
```

**Test Actions:**
- Resize browser window
- Use DevTools responsive mode
- Test on real mobile device

---

## 12. Error Handling Test

**Test 1: Backend Error**
```
Simulate: Backend returns 500 error
Expected: Error message displayed
Should NOT: Crash the UI
```

**Test 2: Network Timeout**
```
Simulate: Slow/offline network
Expected: Loading state persists
Retry option available
```

**Test 3: Invalid Response**
```
Simulate: Backend returns malformed JSON
Expected: Graceful fallback
Error boundary catches
```

---

## 13. Performance Test

**Metrics to Check:**
- Initial render: < 200ms
- Question transition: < 100ms
- Progress bar animation: 60fps smooth
- Sidebar updates: Real-time (no lag)
- BOQ category expand: < 50ms

**Tools:**
- React DevTools Profiler
- Chrome Lighthouse
- Network tab (check API calls)

---

## 14. Accessibility Test

**Keyboard Navigation:**
```
Tab: Moves through options
Enter: Selects/submits
Escape: Closes dropdowns
Arrow keys: Navigate options (in SearchableSelect)
```

**Screen Reader:**
```
Question read aloud
Options announced
Progress updates announced
Success message announced
```

**Color Contrast:**
```
All text: WCAG AA compliant
Focus indicators: Visible and distinct
```

---

## 15. Console Errors Check

**Open Browser DevTools → Console**

**Should NOT see:**
- ❌ Import errors
- ❌ PropTypes warnings
- ❌ Key prop warnings
- ❌ Unhandled promise rejections
- ❌ React hydration errors

**May see (OK):**
- ℹ️ Info logs from backend
- ℹ️ Debug logs for conversation state

---

## Quick Test Script

Copy/paste into browser console to verify data structure:

```javascript
// Test data structure
const testData = {
  intent: "conversational_boq",
  data: {
    conversation_state: {
      conversation_id: "test-123",
      current_chapter: "hotel_dna",
      current_step: "q1_hotel_type",
      collected_data: {}
    },
    question: "How would you classify this hotel?",
    question_type: "single_choice",
    options: [
      { value: "Resort", label: "Resort", description: "Leisure property" },
      { value: "Business Hotel", label: "Business Hotel" }
    ],
    progress: {
      total_chapters: 6,
      completed_chapters: 0,
      percentage: 5,
      current_chapter: "hotel_dna"
    },
    collected_summary: {},
    ui_type: "question_card"
  }
};

console.log("Test data structure:", testData);
// Should log complete object without errors
```

---

## Automated Test Commands

```bash
# Run linting
npm run lint

# Run build (catches TypeScript/import errors)
npm run build

# Run tests (if configured)
npm test

# Check bundle size
npm run build
ls -lh dist/
```

---

## Issue Debugging

### Issue: Component not rendering

**Check:**
1. AIRenderer has correct import
2. Intent matches exactly: `"conversational_boq"`
3. Data prop passed correctly
4. onSendMessage prop is function

**Fix:**
```jsx
// In Chat.jsx or similar
<AIRenderer 
  response={aiResponse} 
  onFormSubmit={handleSendMessage} // Must be function
/>
```

### Issue: Options not clickable

**Check:**
1. `disabled` prop not set
2. `onSelect` function provided
3. Options array not empty
4. Event handlers not prevented

**Fix:**
```jsx
<OptionsButtons
  options={options}
  onSelect={(value) => console.log('Selected:', value)}
  disabled={false}
/>
```

### Issue: Progress bar not animating

**Check:**
1. Progress prop structure correct
2. Percentage is number (not string)
3. TailwindCSS transition classes applied
4. Re-render triggered on progress change

**Fix:**
```jsx
// Ensure progress is object with numbers
{
  total_chapters: 6,
  completed_chapters: 1,
  percentage: 16.67, // Must be number
  current_chapter: "hotel_dna"
}
```

### Issue: Sidebar not updating

**Check:**
1. `collectedSummary` prop changing
2. Component re-rendering on prop change
3. Keys in summary match expected fields
4. No memoization preventing update

**Fix:**
```jsx
// Pass new object reference
setCollectedSummary({ ...prev, "Hotel Type": "Resort" });
```

---

## Success Criteria ✅

**Phase 2 Complete When:**
- [x] All 9 components render without errors
- [x] AIRenderer routes to ConversationalBOQ on intent
- [x] Welcome screen displays correctly
- [x] Question flow works for all 5 question types
- [x] Progress bar updates in real-time
- [x] Sidebar shows collected data
- [x] Review screen displays all sections
- [x] Final BOQ shows with download button
- [x] Responsive design works on mobile/tablet/desktop
- [x] No console errors during normal flow
- [x] Back button navigation works
- [x] Loading states display correctly

**Ready for Phase 3: Testing & Refinement** 🎉
