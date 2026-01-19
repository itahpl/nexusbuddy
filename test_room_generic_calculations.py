"""
Test Room Generic BOQ Calculations

Quick test script to verify calculation logic without full API.
"""

import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__), 'nexus-buddy-backend'))

from app.utils.room_generic_calculator import RoomGenericCalculator


def test_calculation_formulas():
    """Test various formula patterns."""
    
    print("=" * 60)
    print("Room Generic Product Calculation Tests")
    print("=" * 60)
    
    # Test hotel properties
    hotel_props = {
        'total_rooms': 150,
        'single_king_rooms': 90,
        'double_queen_rooms': 60,
        'service_apartment_rooms': 20,
        'has_onsite_laundry': True
    }
    
    calc = RoomGenericCalculator(hotel_props)
    
    print(f"\nHotel Properties:")
    print(f"  Total Rooms: {calc.total_rooms}")
    print(f"  Bed Count: {calc.bed_count} (90 single + 60*2 double)")
    print(f"  Kitchen Count: {calc.kitchen_count}")
    print(f"  Has Onsite Laundry: {calc.has_onsite_laundry}")
    
    # Test cases
    test_cases = [
        {
            "name": "Mattress King/Single",
            "determining_logic": "Room Count",
            "qty_per_room": "1 1",
            "par_level": None,
            "expected": 150
        },
        {
            "name": "Minibar",
            "determining_logic": "Room Count",
            "qty_per_room": "1 1.05",
            "par_level": None,
            "expected": 158  # ceil(150 * 1.05)
        },
        {
            "name": "Logger Unit",
            "determining_logic": "Room Count",
            "qty_per_room": "1 Per 100 Room 1 Unit",
            "par_level": None,
            "expected": 2  # ceil(150/100) * 1
        },
        {
            "name": "Bath Mat (with laundry)",
            "determining_logic": "Room Count",
            "qty_per_room": "1 4 Par for no on site laundry | 3 Par for on site laundry",
            "par_level": None,
            "expected": 450  # 3 * 150 (laundry=True)
        },
        {
            "name": "Bath Pillow",
            "determining_logic": "Room Count",
            "qty_per_room": "1 1.2",
            "par_level": None,
            "expected": 180  # ceil(150 * 1.2)
        },
        {
            "name": "Tumbler/Rinsing Glass",
            "determining_logic": "Room Count",
            "qty_per_room": "1 2",
            "par_level": None,
            "expected": 300  # 2 * 150
        },
        {
            "name": "Hairdryer",
            "determining_logic": "Room Count",
            "qty_per_room": "1 1.1",
            "par_level": None,
            "expected": 165  # ceil(150 * 1.1)
        },
        {
            "name": "Bathrobe Ladies & Gents",
            "determining_logic": "Room Count",
            "qty_per_room": "1 3 Par",
            "par_level": None,
            "expected": 450  # 3 * 150
        },
        {
            "name": "Bathrobe XL & XXL",
            "determining_logic": "Room Count",
            "qty_per_room": None,
            "par_level": "Available for 10 Adults x 3 par level (Minimum Standard)",
            "expected": 450  # ceil(150/10) * 10 * 3
        },
        {
            "name": "Adapter - Universal",
            "determining_logic": "Room Count",
            "qty_per_room": None,
            "par_level": "5% of the room",
            "expected": 8  # ceil(150 * 5%)
        },
        {
            "name": "Hair Straightener",
            "determining_logic": "Room Count",
            "qty_per_room": None,
            "par_level": "2% of the room",
            "expected": 3  # ceil(150 * 2%)
        },
        {
            "name": "Humidifier",
            "determining_logic": "Room Count",
            "qty_per_room": "1 per 50 room",
            "par_level": None,
            "expected": 3  # ceil(150/50)
        },
        {
            "name": "De-Humidifier",
            "determining_logic": "Room Count",
            "qty_per_room": "1 per 100 room",
            "par_level": None,
            "expected": 2  # ceil(150/100)
        },
        {
            "name": "Babycrib",
            "determining_logic": "Room Count",
            "qty_per_room": "1 crib per 50 room",
            "par_level": None,
            "expected": 3  # ceil(150/50)
        },
        {
            "name": "Rollaway Bed",
            "determining_logic": "Room Count",
            "qty_per_room": "1 bed per 20 room",
            "par_level": None,
            "expected": 8  # ceil(150/20)
        },
    ]
    
    print(f"\n{'Product':<30} {'Formula':<50} {'Expected':<10} {'Actual':<10} {'Status':<10}")
    print("-" * 120)
    
    passed = 0
    failed = 0
    
    for test in test_cases:
        qty = calc.calculate_quantity(
            determining_logic=test["determining_logic"],
            qty_per_room=test["qty_per_room"],
            par_level=test["par_level"]
        )
        
        expected = test["expected"]
        status = "✓ PASS" if qty == expected else "✗ FAIL"
        
        formula = test["qty_per_room"] or test["par_level"] or "N/A"
        formula = formula[:47] + "..." if len(formula) > 50 else formula
        
        print(f"{test['name']:<30} {formula:<50} {expected:<10} {qty:<10} {status:<10}")
        
        if qty == expected:
            passed += 1
        else:
            failed += 1
    
    print("-" * 120)
    print(f"\nResults: {passed} passed, {failed} failed out of {len(test_cases)} tests")
    
    if failed == 0:
        print("✓ All tests passed!")
    else:
        print(f"✗ {failed} test(s) failed")
    
    return failed == 0


def test_determining_logic():
    """Test different determining logic types."""
    
    print("\n" + "=" * 60)
    print("Determining Logic Tests")
    print("=" * 60)
    
    hotel_props = {
        'total_rooms': 150,
        'single_king_rooms': 90,
        'double_queen_rooms': 60,
        'service_apartment_rooms': 20,
        'has_onsite_laundry': False
    }
    
    calc = RoomGenericCalculator(hotel_props)
    
    test_cases = [
        ("Room Count", "Room Count", calc.room_count),
        ("Bathroom Count", "Bathroom Count", calc.bathroom_count),
        ("Bed Count", "Bed Count", calc.bed_count),
        ("Bathtub Count", "Bathtub Count", calc.bathtub_count),
        ("Kitchen Count", "Kitchen Count", calc.kitchen_count),
    ]
    
    print(f"\n{'Logic Type':<30} {'Base Count':<15} {'Expected':<15}")
    print("-" * 60)
    
    for name, logic, expected in test_cases:
        base = calc.get_base_count(logic)
        print(f"{name:<30} {base:<15} {expected:<15}")
    
    print("\n✓ Determining logic tests complete")


if __name__ == "__main__":
    success1 = test_calculation_formulas()
    test_determining_logic()
    
    if success1:
        print("\n" + "=" * 60)
        print("✓ ALL TESTS PASSED - Calculation logic working correctly!")
        print("=" * 60)
        sys.exit(0)
    else:
        print("\n" + "=" * 60)
        print("✗ SOME TESTS FAILED - Review calculation logic")
        print("=" * 60)
        sys.exit(1)
