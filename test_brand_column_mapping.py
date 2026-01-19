"""Test Brand Column Mapping for Room BOQ

This tests that brand queries properly map to database columns
to fetch model numbers.
"""

import sys
sys.path.append('nexus-buddy-backend')

from app.agents.room_boq_info_collector import RoomBOQInfoCollector


def test_brand_to_column_mapping():
    """Test that all brands map to correct database columns"""
    print("=" * 70)
    print("TESTING BRAND TO DATABASE COLUMN MAPPING")
    print("=" * 70)
    
    test_cases = [
        # IHG Brands
        ("holiday inn express", "ihg_holiday_inn_express"),
        ("holiday inn", "ihg_holiday_inn"),
        ("voco", "ihg_vocco"),
        ("crown plaza", "ihg_crown_plaza"),
        
        # Accor Brands
        ("mercure", "accor_mercure_grand_mercure"),
        ("grand mercure", "accor_mercure_grand_mercure"),
        ("novotel", "accor_novotel"),
        
        # Marriott Brands
        ("fairfield", "marriott_ffi"),
        ("four points", "marriott_fbs"),
        ("courtyard", "marriott_cy"),
        ("le meridien", "marriott_lm"),
        ("marriott", "marriott_marriott"),
        ("westin", "marriott_westin"),
        ("jw marriott", "marriott_jw"),
        
        # Hyatt Brands
        ("hyatt place", "hyatt_hyatt_place"),
        ("hyatt centric", "hyatt_hyatt_centric"),
        ("hyatt regency", "hyatt_hyatt_regency"),
        
        # Hilton Brands
        ("spark", "hilton_spark"),
        ("hampton", "hilton_hampton"),
        ("hilton garden inn", "hilton_hgi"),
        ("doubletree", "hilton_dth"),
        ("hilton", "hilton_hilton"),
    ]
    
    passed = 0
    failed = 0
    
    for brand_name, expected_column in test_cases:
        actual_column = RoomBOQInfoCollector.BRAND_TO_COLUMN_MAPPING.get(brand_name.lower())
        
        if actual_column == expected_column:
            print(f"✅ {brand_name:25} → {expected_column}")
            passed += 1
        else:
            print(f"❌ {brand_name:25} → Expected: {expected_column}, Got: {actual_column}")
            failed += 1
    
    print("\n" + "=" * 70)
    print(f"RESULTS: {passed} passed, {failed} failed out of {passed + failed} tests")
    print("=" * 70)
    
    return failed == 0


def test_brand_detection_with_column():
    """Test that brand detection returns the database column name"""
    print("\n\n" + "=" * 70)
    print("TESTING BRAND DETECTION WITH COLUMN NAME")
    print("=" * 70)
    
    test_cases = [
        ("westin", "Marriott", "westin", "marriott_westin"),
        ("Holiday Inn Express", "IHG", "holiday inn express", "ihg_holiday_inn_express"),
        ("Hyatt Regency", "Hyatt", "hyatt regency", "hyatt_hyatt_regency"),
        ("Novotel", "Accor", "novotel", "accor_novotel"),
        ("Hampton", "Hilton", "hampton", "hilton_hampton"),
    ]
    
    passed = 0
    failed = 0
    
    for user_input, expected_chain, expected_brand, expected_column in test_cases:
        collector = RoomBOQInfoCollector()
        result = collector.process_input(user_input)
        
        data = result.get("collected_data", {})
        chain = data.get("chain")
        brand = data.get("brand")
        column = data.get("brand_column")
        
        if chain == expected_chain and brand.lower() == expected_brand and column == expected_column:
            print(f"✅ '{user_input:20}' → {chain:10} | {brand:20} | {column}")
            passed += 1
        else:
            print(f"❌ '{user_input:20}'")
            print(f"   Expected: {expected_chain:10} | {expected_brand:20} | {expected_column}")
            print(f"   Got:      {chain:10} | {brand:20} | {column}")
            failed += 1
    
    print("\n" + "=" * 70)
    print(f"RESULTS: {passed} passed, {failed} failed out of {passed + failed} tests")
    print("=" * 70)
    
    return failed == 0


def test_full_conversation_with_brand_column():
    """Test complete conversation flow with brand column tracking"""
    print("\n\n" + "=" * 70)
    print("TESTING FULL CONVERSATION WITH BRAND COLUMN")
    print("=" * 70)
    
    collector = RoomBOQInfoCollector()
    
    # Step 1: User says "Westin"
    print("\nUSER: Westin")
    result = collector.process_input("Westin")
    print(f"BOT: {result['question'][:60]}...")
    
    data = result['collected_data']
    print(f"\n📊 Collected Data:")
    print(f"   Chain: {data.get('chain')}")
    print(f"   Brand: {data.get('brand')}")
    print(f"   Brand Column: {data.get('brand_column')}")
    
    # Verify brand column is set
    if data.get('brand_column') == 'marriott_westin':
        print("✅ Brand column correctly set to 'marriott_westin'")
        status = True
    else:
        print(f"❌ Brand column incorrect: {data.get('brand_column')}")
        status = False
    
    # Continue with room count
    print("\nUSER: 200")
    result = collector.process_input("200")
    
    # Continue with room types
    print("\nUSER: 150 king, 50 queen")
    result = collector.process_input("150 king, 50 queen")
    
    # Skip to completion
    collector.process_input("1")  # bathrooms
    collector.process_input("30")  # bathtubs
    collector.process_input("0")  # kitchens
    collector.process_input("yes")  # laundry
    result = collector.process_input("yes")  # confirm
    
    final_data = result['collected_data']
    print(f"\n📋 Final Summary:")
    print(f"   Hotel Type: {final_data.get('hotel_type')}")
    print(f"   Chain: {final_data.get('chain')}")
    print(f"   Brand: {final_data.get('brand')}")
    print(f"   Brand Column: {final_data.get('brand_column')}")
    print(f"   Total Rooms: {final_data.get('total_rooms')}")
    print(f"   Complete: {result.get('complete')}")
    
    if result.get('complete') and final_data.get('brand_column') == 'marriott_westin':
        print("\n✅ Full conversation completed with correct brand column")
        return True and status
    else:
        print("\n❌ Conversation incomplete or brand column incorrect")
        return False


def display_all_mappings():
    """Display all available brand-to-column mappings"""
    print("\n\n" + "=" * 70)
    print("ALL AVAILABLE BRAND-TO-COLUMN MAPPINGS")
    print("=" * 70)
    
    mapping = RoomBOQInfoCollector.BRAND_TO_COLUMN_MAPPING
    
    # Group by chain
    chains = {
        "IHG": [],
        "Marriott": [],
        "Hyatt": [],
        "Hilton": [],
        "Accor": []
    }
    
    for brand, column in sorted(mapping.items()):
        if column.startswith("ihg_"):
            chains["IHG"].append((brand, column))
        elif column.startswith("marriott_"):
            chains["Marriott"].append((brand, column))
        elif column.startswith("hyatt_"):
            chains["Hyatt"].append((brand, column))
        elif column.startswith("hilton_"):
            chains["Hilton"].append((brand, column))
        elif column.startswith("accor_"):
            chains["Accor"].append((brand, column))
    
    for chain_name, brands in chains.items():
        if brands:
            print(f"\n🏨 {chain_name} Brands:")
            for brand, column in brands:
                print(f"   • {brand:25} → {column}")
    
    print("\n" + "=" * 70)
    print(f"Total: {len(mapping)} brand mappings")
    print("=" * 70)


if __name__ == "__main__":
    print("\n🧪 BRAND COLUMN MAPPING - TEST SUITE\n")
    
    all_passed = True
    
    try:
        # Display all available mappings first
        display_all_mappings()
        
        # Run tests
        test1 = test_brand_to_column_mapping()
        test2 = test_brand_detection_with_column()
        test3 = test_full_conversation_with_brand_column()
        
        all_passed = test1 and test2 and test3
        
        if all_passed:
            print("\n\n" + "=" * 70)
            print("✅ ALL TESTS PASSED!")
            print("=" * 70)
            print("\n💡 Usage Example:")
            print("   User: 'I want to create a BOQ for rooms'")
            print("   Bot: 'What kind of hotel?'")
            print("   User: 'Westin'")
            print("   Bot: → Sets brand_column='marriott_westin'")
            print("   → Fetches products WHERE marriott_westin IS NOT NULL")
            print("   → Uses model numbers from marriott_westin column")
        else:
            print("\n\n" + "=" * 70)
            print("❌ SOME TESTS FAILED")
            print("=" * 70)
        
    except Exception as e:
        print(f"\n\n❌ TEST SUITE FAILED: {e}")
        import traceback
        traceback.print_exc()
        all_passed = False
    
    exit(0 if all_passed else 1)
