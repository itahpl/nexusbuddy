"""
Sample script to seed brand standards data from past BOQ.

This script demonstrates how to structure and upload brand standards data.
You can modify this to parse your actual BOQ Excel/CSV files.
"""
import requests
import json
from typing import Dict, Any, List

# API Configuration
API_BASE_URL = "http://localhost:8000/api/v1"
# You'll need to get this token by logging in first
AUTH_TOKEN = "your_jwt_token_here"

headers = {
    "Authorization": f"Bearer {AUTH_TOKEN}",
    "Content-Type": "application/json"
}


def create_sample_brand_standards() -> Dict[str, Any]:
    """Create sample brand standards structure.
    
    Modify this to match your actual BOQ data extraction.
    """
    
    standards = {
        "sheets": [
            # Guest Room Standards
            {
                "area_name": "Guest Room",
                "area_code": "GUEST_ROOM",
                "room_type": "Deluxe King",
                "products": [
                    {
                        "product_name": "Bed Sheet Set",
                        "model_no": "BS-K-300TC",
                        "specification": "300 Thread Count, Egyptian Cotton, White, King Size",
                        "unit": "set",
                        "quantity_per_outlet": 3,  # 3 sets per room (on bed + 2 backup)
                        "unit_price": 2500,
                        "brand": "Welspun",
                        "category": "Linen"
                    },
                    {
                        "product_name": "Pillow",
                        "model_no": "PIL-MF-001",
                        "specification": "Medium Firm, Microfiber Fill, 18x28 inches",
                        "unit": "piece",
                        "quantity_per_outlet": 6,  # 4 on bed + 2 backup
                        "unit_price": 800,
                        "brand": "Sleepwell",
                        "category": "Linen"
                    },
                    {
                        "product_name": "Bath Towel",
                        "model_no": "BT-600GSM",
                        "specification": "600 GSM, 100% Cotton, White, 30x60 inches",
                        "unit": "piece",
                        "quantity_per_outlet": 6,  # 2 in use + 4 backup
                        "unit_price": 450,
                        "brand": "Trident",
                        "category": "Linen"
                    },
                    {
                        "product_name": "Hand Towel",
                        "model_no": "HT-500GSM",
                        "specification": "500 GSM, 100% Cotton, White, 16x30 inches",
                        "unit": "piece",
                        "quantity_per_outlet": 6,
                        "unit_price": 250,
                        "brand": "Trident",
                        "category": "Linen"
                    },
                    {
                        "product_name": "Duvet",
                        "model_no": "DV-K-001",
                        "specification": "All Season, Microfiber, King Size, White",
                        "unit": "piece",
                        "quantity_per_outlet": 2,
                        "unit_price": 3500,
                        "brand": "Sleep Fine",
                        "category": "Linen"
                    },
                    {
                        "product_name": "Bathrobe",
                        "model_no": "BR-WAFFLE-L",
                        "specification": "Waffle Weave, 100% Cotton, White, L Size",
                        "unit": "piece",
                        "quantity_per_outlet": 2,
                        "unit_price": 1200,
                        "brand": "Spaces",
                        "category": "Linen"
                    },
                    {
                        "product_name": "Welcome Amenities Kit",
                        "model_no": "AMN-DLX-001",
                        "specification": "Shampoo, Conditioner, Soap, Lotion, Shower Cap",
                        "unit": "kit",
                        "quantity_per_outlet": 1.5,  # 1.5 kits per room for wastage
                        "unit_price": 350,
                        "brand": "Forest Essentials",
                        "category": "Amenities"
                    },
                    {
                        "product_name": "Tea/Coffee Kit",
                        "model_no": "TCK-001",
                        "specification": "Electric Kettle, Cups, Tea Bags, Coffee Sachets",
                        "unit": "set",
                        "quantity_per_outlet": 1,
                        "unit_price": 2500,
                        "brand": "Philips",
                        "category": "In-Room Amenities"
                    },
                ],
            },
            
            # Kitchen Standards
            {
                "area_name": "Kitchen",
                "area_code": "KITCHEN",
                "products": [
                    {
                        "product_name": "Stainless Steel Work Table",
                        "model_no": "ST-WT-2460",
                        "specification": "24x60 inches, 18 Gauge SS304, with undershelf",
                        "unit": "piece",
                        "quantity_per_outlet": 5,  # 5 work tables per kitchen
                        "unit_price": 18000,
                        "brand": "Ekco",
                        "category": "Kitchen Equipment"
                    },
                    {
                        "product_name": "Commercial Gas Range",
                        "model_no": "CGR-6B-001",
                        "specification": "6 Burner, Heavy Duty, SS Body",
                        "unit": "piece",
                        "quantity_per_outlet": 2,
                        "unit_price": 125000,
                        "brand": "Hobart",
                        "category": "Kitchen Equipment"
                    },
                    {
                        "product_name": "Commercial Refrigerator",
                        "model_no": "REF-4D-SS",
                        "specification": "4 Door, 1200L, SS, -18°C to +8°C",
                        "unit": "piece",
                        "quantity_per_outlet": 1,
                        "unit_price": 185000,
                        "brand": "Blue Star",
                        "category": "Kitchen Equipment"
                    },
                    {
                        "product_name": "Chef Knife Set",
                        "model_no": "CKS-PRO-12",
                        "specification": "12 Piece Professional Set with Case",
                        "unit": "set",
                        "quantity_per_outlet": 3,
                        "unit_price": 25000,
                        "brand": "Zwilling",
                        "category": "Kitchen Tools"
                    },
                    {
                        "product_name": "Cooking Utensils Set",
                        "model_no": "CUS-SS-20",
                        "specification": "20 Piece SS Utensils with Holder",
                        "unit": "set",
                        "quantity_per_outlet": 2,
                        "unit_price": 8500,
                        "brand": "Vinod",
                        "category": "Kitchen Tools"
                    },
                ],
            },
            
            # Bar Standards
            {
                "area_name": "Bar",
                "area_code": "BAR",
                "products": [
                    {
                        "product_name": "Bar Counter with Sink",
                        "model_no": "BC-SS-8FT",
                        "specification": "8 Feet, SS Top, Built-in Sink, Storage",
                        "unit": "piece",
                        "quantity_per_outlet": 1,
                        "unit_price": 150000,
                        "brand": "Custom",
                        "category": "Bar Furniture"
                    },
                    {
                        "product_name": "Bar Stool",
                        "model_no": "BS-HB-001",
                        "specification": "High Back, Leather, Swivel, Chrome Base",
                        "unit": "piece",
                        "quantity_per_outlet": 15,
                        "unit_price": 8500,
                        "brand": "Godrej Interio",
                        "category": "Bar Furniture"
                    },
                    {
                        "product_name": "Wine Glasses Set",
                        "model_no": "WG-CRYSTAL-24",
                        "specification": "24 Piece Crystal Wine Glasses, Assorted",
                        "unit": "set",
                        "quantity_per_outlet": 3,
                        "unit_price": 12000,
                        "brand": "Bohemia",
                        "category": "Glassware"
                    },
                    {
                        "product_name": "Cocktail Shaker Set",
                        "model_no": "CS-PRO-10",
                        "specification": "10 Piece Professional Bartender Kit",
                        "unit": "set",
                        "quantity_per_outlet": 2,
                        "unit_price": 5500,
                        "brand": "BarWorld",
                        "category": "Bar Tools"
                    },
                ],
            },
            
            # Restaurant Standards
            {
                "area_name": "Restaurant",
                "area_code": "RESTAURANT",
                "products": [
                    {
                        "product_name": "Dining Table",
                        "model_no": "DT-4S-001",
                        "specification": "4 Seater, Wooden Top, Metal Base",
                        "unit": "piece",
                        "quantity_per_outlet": 20,  # 20 tables per restaurant
                        "unit_price": 18000,
                        "brand": "Durian",
                        "category": "Restaurant Furniture"
                    },
                    {
                        "product_name": "Dining Chair",
                        "model_no": "DC-UPH-001",
                        "specification": "Upholstered, Wooden Frame, Fabric Seat",
                        "unit": "piece",
                        "quantity_per_outlet": 80,  # 4 chairs per table
                        "unit_price": 4500,
                        "brand": "Durian",
                        "category": "Restaurant Furniture"
                    },
                    {
                        "product_name": "Crockery Set",
                        "model_no": "CRK-BONE-100",
                        "specification": "100 Piece Bone China, White with Gold Rim",
                        "unit": "set",
                        "quantity_per_outlet": 3,
                        "unit_price": 45000,
                        "brand": "Larah by Borosil",
                        "category": "Tableware"
                    },
                    {
                        "product_name": "Cutlery Set",
                        "model_no": "CTL-SS-100",
                        "specification": "100 Piece SS Cutlery, Fine Dining",
                        "unit": "set",
                        "quantity_per_outlet": 3,
                        "unit_price": 25000,
                        "brand": "Milano",
                        "category": "Tableware"
                    },
                ],
            },
        ],
        
        # Metadata about the source BOQ
        "metadata": {
            "source_hotel": "Taj Palace Mumbai",
            "total_rooms": 300,
            "star_rating": 5,
            "property_type": "luxury",
            "city": "Mumbai",
            "last_updated": "2024-12-27",
            "extracted_by": "Admin User",
            "notes": "Sample standards extracted from historical BOQ data"
        }
    }
    
    return standards


def upload_brand_standards(brand_id: str, standards: Dict[str, Any]):
    """Upload brand standards to the API."""
    
    url = f"{API_BASE_URL}/brands/{brand_id}/standards"
    
    payload = {"standards": standards}
    
    try:
        response = requests.put(url, headers=headers, json=payload)
        response.raise_for_status()
        
        result = response.json()
        print(f"✅ Success: {result.get('message')}")
        print(f"   Sheets uploaded: {result.get('sheets_count')}")
        return result
        
    except requests.exceptions.HTTPError as e:
        print(f"❌ Error: {e}")
        print(f"   Response: {e.response.text}")
        return None
    except Exception as e:
        print(f"❌ Error: {str(e)}")
        return None


def list_all_brands():
    """List all brands to find the brand_id."""
    
    url = f"{API_BASE_URL}/brands/all"
    
    try:
        response = requests.get(url, headers=headers)
        response.raise_for_status()
        
        result = response.json()
        brands = result.get("brands", [])
        
        print(f"\n📋 Found {len(brands)} brands:\n")
        for brand in brands:
            has_std = "✓" if brand.get("has_standards") else "✗"
            print(f"{has_std} {brand['brand_name']:<30} ({brand['brand_category']:<10}) - {brand['chain_name']}")
            print(f"   Brand ID: {brand['brand_id']}")
            if brand.get("has_standards"):
                print(f"   Standards: {brand.get('sheets_count')} sheets")
            print()
        
        return brands
        
    except Exception as e:
        print(f"❌ Error listing brands: {str(e)}")
        return []


if __name__ == "__main__":
    print("=" * 80)
    print("Brand Standards Seeding Script")
    print("=" * 80)
    
    # Step 1: List all brands
    print("\nStep 1: Listing all brands...")
    brands = list_all_brands()
    
    if not brands:
        print("\n❌ No brands found. Please add hotel chains and brands first.")
        print("   You can use the admin CSV import to upload hotel_chains.csv and hotel_brands.csv")
        exit(1)
    
    # Step 2: Choose a brand (or modify this to upload for specific brands)
    print("\nStep 2: Upload standards data")
    print("\n⚠️  IMPORTANT: Update the AUTH_TOKEN variable at the top of this script")
    print("   1. Login to get JWT token")
    print("   2. Replace 'your_jwt_token_here' with actual token")
    print("   3. Update brand_id below with the brand you want to seed")
    print("\nExample usage:")
    print("   brand_id = 'paste-brand-id-from-above-list'")
    print("   standards = create_sample_brand_standards()")
    print("   upload_brand_standards(brand_id, standards)")
    
    # Uncomment and modify these lines to actually upload:
    # brand_id = "paste-your-brand-id-here"
    # standards = create_sample_brand_standards()
    # upload_brand_standards(brand_id, standards)
    
    print("\n💡 TIP: Modify the create_sample_brand_standards() function to match")
    print("   your actual BOQ data structure from Excel/CSV files.")
