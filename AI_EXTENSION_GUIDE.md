# Extending the AI Conversational System

## Adding a New Intent Type

This guide shows how to add a custom intent with a full-screen UI component.

### Example: Adding a "Product Comparison" Intent

Let's say you want to compare individual products side-by-side.

---

## Step 1: Backend - Add Intent Handler

**File:** `app/api/v1/endpoints/ai.py`

```python
async def _detect_intent(query: str, db: Session) -> str:
    query_lower = query.lower()
    
    # ... existing intents ...
    
    # Add your new intent detection
    if any(kw in query_lower for kw in ["compare products", "product comparison", "vs"]):
        return "product_comparison"
    
    return "text_response"
```

Add the handler:

```python
async def _handle_product_comparison(query: str, db: Session) -> AIResponse:
    """Compare two or more products side-by-side."""
    
    # Parse product names from query
    # For demo, let's fetch 2 random products
    sql = """
        SELECT 
            gp.product_name,
            gp.product_code,
            gp.description,
            gp.unit_of_measurement,
            pc.category_name
        FROM generic_products gp
        LEFT JOIN product_categories pc ON gp.category_id = pc.category_id
        WHERE gp.is_active = true
        LIMIT 2
    """
    
    result = db.execute(text(sql))
    rows = result.fetchall()
    
    products = []
    for row in rows:
        products.append({
            "name": row[0],
            "code": row[1],
            "description": row[2] or "No description",
            "unit": row[3] or "pcs",
            "category": row[4] or "Uncategorized",
            "specs": [
                f"Unit: {row[3]}",
                f"Category: {row[4]}",
                "In Stock: Yes",
                "Lead Time: 2-3 days"
            ]
        })
    
    return AIResponse(
        intent="product_comparison",
        title="Product Comparison",
        data={"products": products}
    )
```

Wire it in main router:

```python
@router.post("/respond", response_model=AIResponse)
async def ai_respond(...):
    intent = await _detect_intent(query.query, db)
    
    # ... existing intents ...
    
    elif intent == "product_comparison":
        return await _handle_product_comparison(query.query, db)
```

---

## Step 2: Frontend - Create Component

**File:** `src/components/ai/ProductComparison.jsx`

```jsx
import React from 'react';

const ProductComparison = ({ title, data }) => {
  const { products = [] } = data;

  return (
    <div className="min-h-screen bg-gradient-to-br from-cyan-50 via-white to-blue-50 p-8">
      <div className="max-w-7xl mx-auto">
        {/* Header */}
        <div className="text-center mb-12">
          <h1 className="text-5xl font-bold text-gray-900 mb-4">{title}</h1>
          <p className="text-lg text-gray-600">
            Side-by-side feature comparison
          </p>
        </div>

        {/* Comparison Table */}
        <div className="bg-white rounded-2xl shadow-xl overflow-hidden border border-gray-200">
          <table className="w-full">
            <thead className="bg-gradient-to-r from-cyan-50 to-blue-50">
              <tr>
                <th className="px-6 py-4 text-left text-sm font-semibold text-gray-900">
                  Feature
                </th>
                {products.map((product, idx) => (
                  <th key={idx} className="px-6 py-4 text-center text-sm font-semibold text-gray-900">
                    {product.name}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-200">
              {/* Product Code */}
              <tr className="hover:bg-gray-50">
                <td className="px-6 py-4 text-sm font-medium text-gray-700">
                  Product Code
                </td>
                {products.map((product, idx) => (
                  <td key={idx} className="px-6 py-4 text-center text-sm text-gray-600">
                    <code className="bg-gray-100 px-2 py-1 rounded">
                      {product.code}
                    </code>
                  </td>
                ))}
              </tr>

              {/* Description */}
              <tr className="hover:bg-gray-50">
                <td className="px-6 py-4 text-sm font-medium text-gray-700">
                  Description
                </td>
                {products.map((product, idx) => (
                  <td key={idx} className="px-6 py-4 text-center text-sm text-gray-600">
                    {product.description}
                  </td>
                ))}
              </tr>

              {/* Category */}
              <tr className="hover:bg-gray-50">
                <td className="px-6 py-4 text-sm font-medium text-gray-700">
                  Category
                </td>
                {products.map((product, idx) => (
                  <td key={idx} className="px-6 py-4 text-center">
                    <span className="inline-block px-3 py-1 bg-blue-100 text-blue-700 rounded-full text-xs font-medium">
                      {product.category}
                    </span>
                  </td>
                ))}
              </tr>

              {/* Specifications */}
              <tr className="hover:bg-gray-50">
                <td className="px-6 py-4 text-sm font-medium text-gray-700">
                  Specifications
                </td>
                {products.map((product, idx) => (
                  <td key={idx} className="px-6 py-4">
                    <ul className="space-y-2 text-sm text-gray-600">
                      {product.specs?.map((spec, sIdx) => (
                        <li key={sIdx} className="flex items-center justify-center gap-2">
                          <svg className="w-4 h-4 text-green-500" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                          </svg>
                          {spec}
                        </li>
                      ))}
                    </ul>
                  </td>
                ))}
              </tr>
            </tbody>
          </table>
        </div>

        {/* Action Buttons */}
        <div className="mt-8 flex justify-center gap-4">
          {products.map((product, idx) => (
            <button
              key={idx}
              className="px-6 py-3 bg-gradient-to-r from-cyan-500 to-blue-500 hover:from-cyan-600 hover:to-blue-600 text-white font-semibold rounded-lg transition-all shadow-md hover:shadow-lg"
            >
              Select {product.name}
            </button>
          ))}
        </div>
      </div>
    </div>
  );
};

export default ProductComparison;
```

---

## Step 3: Wire Component to Renderer

**File:** `src/components/ai/AIRenderer.jsx`

```jsx
import ProductComparison from './ProductComparison';

const AIRenderer = ({ response }) => {
  // ... existing code ...

  switch (intent) {
    // ... existing cases ...
    
    case 'product_comparison':
      return <ProductComparison title={title} data={data} />;
    
    default:
      // ... existing default ...
  }
};
```

---

## Step 4: Test Your New Intent

**Queries to try:**
```
compare products
show me product comparison
product A vs product B
```

**Expected Result:**
- Full-screen comparison table
- Products in columns
- Features in rows
- Action buttons at bottom

---

## Advanced: Database-Driven Intents

For more complex intents that need database queries:

### Example: "Show me top vendors"

**Backend:**
```python
async def _handle_top_vendors(query: str, db: Session) -> AIResponse:
    sql = """
        SELECT 
            v.company_name,
            v.rating,
            v.total_reviews,
            v.city,
            v.vendor_type
        FROM vendors v
        WHERE v.is_active = true
        ORDER BY v.rating DESC, v.total_reviews DESC
        LIMIT 10
    """
    
    result = db.execute(text(sql))
    rows = result.fetchall()
    
    vendors = []
    for row in rows:
        vendors.append({
            "name": row[0],
            "rating": float(row[1]) if row[1] else 0.0,
            "reviews": row[2] or 0,
            "location": row[3] or "Unknown",
            "type": row[4] or "General"
        })
    
    return AIResponse(
        intent="vendor_listing",
        title="Top Rated Vendors",
        data={"vendors": vendors}
    )
```

**Frontend Component:**
```jsx
const VendorListing = ({ title, data }) => {
  const { vendors = [] } = data;

  return (
    <div className="min-h-screen bg-gradient-to-br from-emerald-50 via-white to-teal-50 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-5xl font-bold text-gray-900 mb-8">{title}</h1>
        
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {vendors.map((vendor, idx) => (
            <div key={idx} className="bg-white rounded-xl shadow-sm p-6 border border-gray-200">
              <div className="flex items-start justify-between mb-4">
                <h3 className="text-xl font-semibold text-gray-900">{vendor.name}</h3>
                <span className="px-3 py-1 bg-yellow-100 text-yellow-700 rounded-full text-sm font-medium flex items-center gap-1">
                  <svg className="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
                    <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z" />
                  </svg>
                  {vendor.rating.toFixed(1)}
                </span>
              </div>
              
              <p className="text-sm text-gray-600 mb-2">
                {vendor.reviews} reviews • {vendor.location}
              </p>
              
              <span className="inline-block px-3 py-1 bg-emerald-100 text-emerald-700 rounded-full text-xs font-medium">
                {vendor.type}
              </span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};
```

---

## Tips for Custom Intents

### 1. Choose the Right Layout

| Data Type | Recommended Layout |
|-----------|-------------------|
| List of items | Grid (cards) |
| Structured data | Table |
| Long text | Article |
| Options | Comparison |
| Q&A | FAQ |
| Summary | Text response |

### 2. Design Considerations

- Use distinct color schemes per intent type
- Add hover effects for interactivity
- Include relevant icons (lucide-react)
- Provide action buttons when appropriate
- Show metadata (counts, timestamps, etc.)
- Make layouts responsive

### 3. Backend Best Practices

- Always return structured JSON
- Include metadata (timestamps, query echo, etc.)
- Use parameterized queries (prevent SQL injection)
- Limit results (default 50, max 500)
- Handle empty results gracefully
- Add error handling

### 4. Frontend Best Practices

- Show loading states
- Handle errors gracefully
- Provide empty states
- Add export/share options
- Use semantic HTML
- Ensure accessibility (ARIA labels)

---

## Example: Multi-Step Intent

For complex workflows (e.g., wizards), use state:

```jsx
const WizardIntent = ({ title, data }) => {
  const [step, setStep] = useState(1);
  const [formData, setFormData] = useState({});

  const steps = [
    { title: "Select Hotel Type", component: <StepOne /> },
    { title: "Choose Products", component: <StepTwo /> },
    { title: "Review & Confirm", component: <StepThree /> }
  ];

  return (
    <div className="min-h-screen p-8">
      {/* Stepper UI */}
      <div className="max-w-4xl mx-auto">
        <div className="flex justify-between mb-8">
          {steps.map((s, idx) => (
            <div key={idx} className={`flex-1 ${idx + 1 === step ? 'text-blue-600' : 'text-gray-400'}`}>
              <div className="text-center">
                <div className="w-10 h-10 mx-auto rounded-full bg-current text-white flex items-center justify-center">
                  {idx + 1}
                </div>
                <p className="text-sm mt-2">{s.title}</p>
              </div>
            </div>
          ))}
        </div>
        
        {/* Current Step Content */}
        {steps[step - 1].component}
        
        {/* Navigation */}
        <div className="flex justify-between mt-8">
          <button
            onClick={() => setStep(step - 1)}
            disabled={step === 1}
            className="px-6 py-2 border border-gray-300 rounded-lg disabled:opacity-50"
          >
            Previous
          </button>
          <button
            onClick={() => setStep(step + 1)}
            disabled={step === steps.length}
            className="px-6 py-2 bg-blue-600 text-white rounded-lg disabled:opacity-50"
          >
            {step === steps.length ? 'Finish' : 'Next'}
          </button>
        </div>
      </div>
    </div>
  );
};
```

---

## Debugging Tips

### Backend

```python
# Add logging
logger.info("Handling intent", intent=intent, query=query)

# Print SQL for debugging
print(f"SQL: {sql}")
print(f"Params: {params}")

# Check response structure
print(f"Response: {response.model_dump()}")
```

### Frontend

```jsx
// Log response structure
console.log('AI Response:', response);

// Inspect data
useEffect(() => {
  console.log('Title:', title);
  console.log('Data:', data);
}, [title, data]);

// Add error boundary
class ErrorBoundary extends React.Component {
  componentDidCatch(error, info) {
    console.error('Component error:', error, info);
  }
  render() {
    return this.props.children;
  }
}
```

---

## Publishing Your Custom Intent

Once you've built and tested your custom intent:

1. ✅ Add to documentation
2. ✅ Add example queries to welcome screen
3. ✅ Add to quick actions if common
4. ✅ Write unit tests
5. ✅ Update README with screenshots
6. ✅ Share with team

---

**Happy building!** 🚀 The system is designed to be infinitely extensible—add as many custom intents as your application needs.
