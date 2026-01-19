# Human-Readable Dropdowns Implementation Guide

## Overview
This guide shows how to implement user-friendly dropdowns in your admin UI that display category names and area names instead of UUIDs.

---

## Backend Implementation

### Step 1: Add Dropdown Endpoints to Admin API

Add these endpoints to `nexus-buddy-backend/app/api/v1/endpoints/admin.py`:

```python
# Add these new endpoints at the end of the file

@router.get("/dropdowns/categories")
async def get_categories_dropdown(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """
    Get categories for dropdown selection
    Returns: [{"value": uuid, "label": "Category Name", "description": "..."}]
    """
    result = db.execute(text("""
        SELECT 
            category_id as value,
            category_name as label,
            description
        FROM product_categories
        WHERE is_active = true
        ORDER BY category_name
    """))
    
    return [{"value": str(row.value), "label": row.label, "description": row.description} 
            for row in result]


@router.get("/dropdowns/areas")
async def get_areas_dropdown(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """
    Get hotel areas for dropdown selection
    Returns: [{"value": uuid, "label": "Area Name", "area_type": "..."}]
    """
    result = db.execute(text("""
        SELECT 
            area_id as value,
            area_name as label,
            area_type,
            description
        FROM hotel_areas
        WHERE is_active = true
        ORDER BY area_type, area_name
    """))
    
    return [{"value": str(row.value), "label": row.label, "area_type": row.area_type, "description": row.description} 
            for row in result]


@router.get("/dropdowns/{table_name}/{id_field}/{label_field}")
async def get_generic_dropdown(
    table_name: str,
    id_field: str,
    label_field: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """
    Generic dropdown endpoint for any table
    Example: /dropdowns/vendors/vendor_id/vendor_name
    """
    # Security: Whitelist allowed tables to prevent SQL injection
    allowed_tables = [
        'product_categories', 'hotel_areas', 'vendors', 'brands', 
        'hotel_room_categories', 'suppliers', 'generic_products'
    ]
    
    if table_name not in allowed_tables:
        raise HTTPException(status_code=400, detail=f"Table '{table_name}' not allowed")
    
    # Basic SQL injection prevention for field names (alphanumeric + underscore only)
    import re
    if not re.match(r'^[a-zA-Z_][a-zA-Z0-9_]*$', id_field) or not re.match(r'^[a-zA-Z_][a-zA-Z0-9_]*$', label_field):
        raise HTTPException(status_code=400, detail="Invalid field names")
    
    result = db.execute(text(f"""
        SELECT 
            {id_field} as value,
            {label_field} as label
        FROM {table_name}
        WHERE is_active = true
        ORDER BY {label_field}
    """))
    
    return [{"value": str(row.value), "label": row.label} for row in result]
```

---

## Frontend Implementation

### Option 1: React Hook for Dropdowns

Create a reusable hook: `nexus-buddy-frontend/src/hooks/useDropdown.js`

```javascript
import { useState, useEffect } from 'react';
import axios from 'axios';

const API_BASE_URL = 'http://localhost:8000/api/v1';

/**
 * Custom hook to fetch dropdown data
 * @param {string} dropdownType - 'categories', 'areas', or 'generic'
 * @param {object} genericParams - For generic endpoint: {table, idField, labelField}
 */
export const useDropdown = (dropdownType, genericParams = null) => {
    const [options, setOptions] = useState([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState(null);

    useEffect(() => {
        const fetchDropdownData = async () => {
            try {
                setLoading(true);
                const token = localStorage.getItem('token');
                
                let url = '';
                if (dropdownType === 'categories') {
                    url = `${API_BASE_URL}/admin/dropdowns/categories`;
                } else if (dropdownType === 'areas') {
                    url = `${API_BASE_URL}/admin/dropdowns/areas`;
                } else if (dropdownType === 'generic' && genericParams) {
                    const { table, idField, labelField } = genericParams;
                    url = `${API_BASE_URL}/admin/dropdowns/${table}/${idField}/${labelField}`;
                }

                const response = await axios.get(url, {
                    headers: { Authorization: `Bearer ${token}` }
                });

                setOptions(response.data);
                setError(null);
            } catch (err) {
                setError(err.message);
                console.error('Error fetching dropdown data:', err);
            } finally {
                setLoading(false);
            }
        };

        fetchDropdownData();
    }, [dropdownType, genericParams]);

    return { options, loading, error };
};
```

### Option 2: Reusable Dropdown Component

Create: `nexus-buddy-frontend/src/components/admin/SmartDropdown.jsx`

```jsx
import React from 'react';
import { useDropdown } from '../../hooks/useDropdown';

/**
 * Smart dropdown component with auto-loading options
 * @param {string} type - 'categories', 'areas', or 'generic'
 * @param {string} name - Form field name
 * @param {string} value - Selected value (UUID)
 * @param {function} onChange - Change handler
 * @param {object} genericParams - For generic type: {table, idField, labelField}
 * @param {boolean} required - Whether field is required
 * @param {string} placeholder - Placeholder text
 */
const SmartDropdown = ({ 
    type, 
    name, 
    value, 
    onChange, 
    genericParams = null,
    required = false,
    placeholder = "Select an option..."
}) => {
    const { options, loading, error } = useDropdown(type, genericParams);

    if (loading) {
        return (
            <select name={name} disabled>
                <option>Loading...</option>
            </select>
        );
    }

    if (error) {
        return (
            <select name={name} disabled>
                <option>Error loading options</option>
            </select>
        );
    }

    return (
        <select
            name={name}
            value={value || ''}
            onChange={onChange}
            required={required}
            className="form-control"
        >
            <option value="">{placeholder}</option>
            {options.map(option => (
                <option key={option.value} value={option.value}>
                    {option.label}
                </option>
            ))}
        </select>
    );
};

export default SmartDropdown;
```

### Option 3: Usage in Product Form

Example: `nexus-buddy-frontend/src/pages/admin/ProductForm.jsx`

```jsx
import React, { useState } from 'react';
import SmartDropdown from '../../components/admin/SmartDropdown';
import axios from 'axios';

const ProductForm = () => {
    const [formData, setFormData] = useState({
        product_name: '',
        product_code: '',
        category_id: '',
        unit_of_measurement: 'pcs',
        description: '',
        is_active: true
    });

    const handleChange = (e) => {
        const { name, value, type, checked } = e.target;
        setFormData(prev => ({
            ...prev,
            [name]: type === 'checkbox' ? checked : value
        }));
    };

    const handleSubmit = async (e) => {
        e.preventDefault();
        
        try {
            const token = localStorage.getItem('token');
            const response = await axios.post(
                'http://localhost:8000/api/v1/admin/tables/generic_products/rows',
                formData,
                { headers: { Authorization: `Bearer ${token}` } }
            );
            
            alert('Product created successfully!');
            // Reset form or redirect
        } catch (error) {
            alert(`Error: ${error.response?.data?.detail || error.message}`);
        }
    };

    return (
        <div className="container mt-4">
            <h2>Add New Product</h2>
            <form onSubmit={handleSubmit}>
                <div className="mb-3">
                    <label className="form-label">Product Name *</label>
                    <input
                        type="text"
                        name="product_name"
                        value={formData.product_name}
                        onChange={handleChange}
                        className="form-control"
                        required
                    />
                </div>

                <div className="mb-3">
                    <label className="form-label">Product Code *</label>
                    <input
                        type="text"
                        name="product_code"
                        value={formData.product_code}
                        onChange={handleChange}
                        className="form-control"
                        required
                    />
                </div>

                <div className="mb-3">
                    <label className="form-label">Category *</label>
                    <SmartDropdown
                        type="categories"
                        name="category_id"
                        value={formData.category_id}
                        onChange={handleChange}
                        required
                        placeholder="Select a category..."
                    />
                </div>

                <div className="mb-3">
                    <label className="form-label">Unit of Measurement *</label>
                    <select
                        name="unit_of_measurement"
                        value={formData.unit_of_measurement}
                        onChange={handleChange}
                        className="form-control"
                        required
                    >
                        <option value="pcs">Pieces (pcs)</option>
                        <option value="kg">Kilogram (kg)</option>
                        <option value="ltr">Liter (ltr)</option>
                        <option value="pair">Pair</option>
                        <option value="set">Set</option>
                        <option value="box">Box</option>
                    </select>
                </div>

                <div className="mb-3">
                    <label className="form-label">Description (PAR info)</label>
                    <input
                        type="text"
                        name="description"
                        value={formData.description}
                        onChange={handleChange}
                        className="form-control"
                        placeholder="e.g., 3 PAR per room"
                    />
                </div>

                <div className="mb-3 form-check">
                    <input
                        type="checkbox"
                        name="is_active"
                        checked={formData.is_active}
                        onChange={handleChange}
                        className="form-check-input"
                        id="is_active"
                    />
                    <label className="form-check-label" htmlFor="is_active">
                        Active
                    </label>
                </div>

                <button type="submit" className="btn btn-primary">
                    Create Product
                </button>
            </form>
        </div>
    );
};

export default ProductForm;
```

### Option 4: Product-Area Mapping Form

Example: `nexus-buddy-frontend/src/pages/admin/ProductAreaMapForm.jsx`

```jsx
import React, { useState } from 'react';
import SmartDropdown from '../../components/admin/SmartDropdown';

const ProductAreaMapForm = () => {
    const [formData, setFormData] = useState({
        generic_product_id: '',
        area_id: '',
        is_essential: true,
        typical_quantity: 1,
        calculation_formula: {}
    });

    const handleChange = (e) => {
        const { name, value, type, checked } = e.target;
        setFormData(prev => ({
            ...prev,
            [name]: type === 'checkbox' ? checked : value
        }));
    };

    const handleSubmit = async (e) => {
        e.preventDefault();
        
        // Build calculation formula
        const formula = {
            type: "per_room",
            multiplier: parseInt(formData.typical_quantity),
            par: parseInt(formData.typical_quantity) > 1
        };

        const payload = {
            ...formData,
            calculation_formula: formula
        };

        // Submit to API...
    };

    return (
        <form onSubmit={handleSubmit}>
            <div className="mb-3">
                <label>Product *</label>
                <SmartDropdown
                    type="generic"
                    genericParams={{
                        table: 'generic_products',
                        idField: 'generic_product_id',
                        labelField: 'product_name'
                    }}
                    name="generic_product_id"
                    value={formData.generic_product_id}
                    onChange={handleChange}
                    required
                />
            </div>

            <div className="mb-3">
                <label>Area *</label>
                <SmartDropdown
                    type="areas"
                    name="area_id"
                    value={formData.area_id}
                    onChange={handleChange}
                    required
                />
            </div>

            <div className="mb-3">
                <label>Typical Quantity (PAR Level)</label>
                <input
                    type="number"
                    name="typical_quantity"
                    value={formData.typical_quantity}
                    onChange={handleChange}
                    className="form-control"
                    min="1"
                />
                <small className="text-muted">
                    Number of items per room/area (PAR level)
                </small>
            </div>

            <div className="mb-3 form-check">
                <input
                    type="checkbox"
                    name="is_essential"
                    checked={formData.is_essential}
                    onChange={handleChange}
                    className="form-check-input"
                />
                <label>Essential Item</label>
            </div>

            <button type="submit" className="btn btn-primary">
                Map Product to Area
            </button>
        </form>
    );
};

export default ProductAreaMapForm;
```

---

## Testing the Implementation

### 1. Test Backend Endpoints

```bash
# Get categories dropdown
curl -X GET "http://localhost:8000/api/v1/admin/dropdowns/categories" \
  -H "Authorization: Bearer YOUR_TOKEN"

# Get areas dropdown
curl -X GET "http://localhost:8000/api/v1/admin/dropdowns/areas" \
  -H "Authorization: Bearer YOUR_TOKEN"

# Get generic dropdown (vendors example)
curl -X GET "http://localhost:8000/api/v1/admin/dropdowns/vendors/vendor_id/vendor_name" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### 2. Test Frontend Component

```jsx
// In any component
import SmartDropdown from './components/admin/SmartDropdown';

function TestComponent() {
    const [categoryId, setCategoryId] = useState('');
    
    return (
        <SmartDropdown
            type="categories"
            name="category_id"
            value={categoryId}
            onChange={(e) => setCategoryId(e.target.value)}
            required
        />
    );
}
```

---

## Benefits

✅ **User-Friendly**: Users see "Furniture - Guest Room" instead of `d71c454d-bee2-4647-974d-865311711c71`

✅ **Auto-Loading**: Dropdown options load automatically from database

✅ **Type-Safe**: UUIDs are still submitted correctly to backend

✅ **Reusable**: Same component works for all foreign key fields

✅ **Maintainable**: Change dropdown options by updating database, no code changes needed

✅ **Searchable**: Users can type to search in dropdown (with enhanced select libraries)

---

## Enhancement: Add Search to Dropdowns

Install a library like `react-select` for enhanced dropdowns:

```bash
npm install react-select
```

Enhanced Dropdown Component:

```jsx
import Select from 'react-select';
import { useDropdown } from '../../hooks/useDropdown';

const SmartSelectDropdown = ({ type, name, value, onChange, ...props }) => {
    const { options, loading } = useDropdown(type);
    
    const selectOptions = options.map(opt => ({
        value: opt.value,
        label: opt.label
    }));
    
    return (
        <Select
            name={name}
            value={selectOptions.find(opt => opt.value === value)}
            onChange={(selected) => onChange({
                target: { name, value: selected?.value || '' }
            })}
            options={selectOptions}
            isLoading={loading}
            isClearable
            isSearchable
            placeholder="Select an option..."
            {...props}
        />
    );
};
```

---

## Summary

1. **Backend**: Add 3 dropdown endpoints to `admin.py`
2. **Frontend Hook**: Create `useDropdown.js` for data fetching
3. **Frontend Component**: Create `SmartDropdown.jsx` for reusable UI
4. **Usage**: Replace manual UUID entry with dropdown components
5. **Enhancement**: Add search functionality with `react-select`

Your admin interface will now show human-readable labels while still maintaining UUID integrity in the database! 🎉
