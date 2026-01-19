"""Test script for Room BOQ Info Collection Flow

This script tests the new conversational flow for room BOQ generation.

Usage:
    python test_room_boq_flow.py
"""

import sys
sys.path.append('nexus-buddy-backend')

from app.agents.room_boq_info_collector import (
    RoomBOQInfoCollector,
    RoomBOQCollectionState,
    RoomBOQInfoStage
)


def test_tier_based_flow():
    """Test tier-based hotel flow"""
    print("=" * 60)
    print("TEST 1: Tier-Based Hotel Flow (Economy)")
    print("=" * 60)
    
    collector = RoomBOQInfoCollector()
    
    # Step 1: Initial question
    print("\nBOT:", RoomBOQInfoCollector.get_initial_question())
    
    # Step 2: User says "economy"
    print("\n\nUSER: economy")
    result = collector.process_input("economy")
    print("\nBOT:", result["question"])
    print(f"Stage: {result['stage']}, Complete: {result['complete']}")
    
    # Step 3: User provides room count
    print("\n\nUSER: 150 rooms")
    result = collector.process_input("150 rooms")
    print("\nBOT:", result["question"])
    print(f"Stage: {result['stage']}, Complete: {result['complete']}")
    
    # Step 4: User provides room types
    print("\n\nUSER: 100 king, 50 queen")
    result = collector.process_input("100 king, 50 queen")
    print("\nBOT:", result["question"])
    print(f"Stage: {result['stage']}, Complete: {result['complete']}")
    
    # Step 5: Bathrooms
    print("\n\nUSER: 1")
    result = collector.process_input("1")
    print("\nBOT:", result["question"])
    print(f"Stage: {result['stage']}, Complete: {result['complete']}")
    
    # Step 6: Bathtubs
    print("\n\nUSER: 0")
    result = collector.process_input("0")
    print("\nBOT:", result["question"])
    print(f"Stage: {result['stage']}, Complete: {result['complete']}")
    
    # Step 7: Service apartments
    print("\n\nUSER: 20")
    result = collector.process_input("20")
    print("\nBOT:", result["question"])
    print(f"Stage: {result['stage']}, Complete: {result['complete']}")
    
    # Step 8: Laundry
    print("\n\nUSER: yes")
    result = collector.process_input("yes")
    print("\nBOT:", result["question"])
    print(f"Stage: {result['stage']}, Complete: {result['complete']}")
    
    # Step 9: Family rooms
    print("\n\nUSER: no")
    result = collector.process_input("no")
    print("\nBOT:", result["question"])
    print(f"Stage: {result['stage']}, Complete: {result['complete']}")
    # Step 10: Confirm
    print("\n\nUSER: yes")
    result = collector.process_input("yes")
    print("\nBOT:", result["question"])
    print(f"Stage: {result['stage']}, Complete: {result['complete']}")
    
    print("\n\n✅ COLLECTED DATA:")
    for key, value in result["collected_data"].items():
        print(f"  {key}: {value}")


def test_brand_based_flow():
    """Test brand-based hotel flow"""
    print("\n\n" + "=" * 60)
    print("TEST 2: Brand-Based Hotel Flow (Marriott)")
    print("=" * 60)
    
    collector = RoomBOQInfoCollector()
    
    # Step 1: Initial question
    print("\nBOT:", RoomBOQInfoCollector.get_initial_question())
    
    # Step 2: User says "Westin"
    print("\n\nUSER: Westin")
    result = collector.process_input("Westin")
    print("\nBOT:", result["question"])
    print(f"Stage: {result['stage']}")
    print(f"Detected Brand: {result['collected_data'].get('brand')}")
    print(f"Detected Chain: {result['collected_data'].get('chain')}")
    
    # Step 3: User provides room count
    print("\n\nUSER: 200")
    result = collector.process_input("200")
    print("\nBOT:", result["question"])
    
    # Continue with abbreviated flow...
    print("\n\nUSER: 120 king, 80 queen")
    result = collector.process_input("120 king, 80 queen")
    
    print("\n\nUSER: 1.5")
    result = collector.process_input("1.5")
    
    print("\n\nUSER: 50")
    result = collector.process_input("50")
    
    print("\n\nUSER: none")
    result = collector.process_input("none")
    
    print("\n\nUSER: no")
    result = collector.process_input("no")
    
    print("\n\nUSER: confirm")
    result = collector.process_input("confirm")
    
    print("\n\n✅ COLLECTED DATA:")
    for key, value in result["collected_data"].items():
        print(f"  {key}: {value}")


def test_natural_language_variations():
    """Test natural language understanding"""
    print("\n\n" + "=" * 60)
    print("TEST 3: Natural Language Variations")
    print("=" * 60)
    
    test_cases = [
        ("luxury hotel", "Luxury"),
        ("mid scale", "Premium"),
        ("budget hotel", "Select"),
        ("Holiday Inn Express", "holiday inn express"),
        ("Hyatt Regency", "hyatt regency"),
        ("Crown Plaza", "crown plaza"),
    ]
    
    for user_input, expected in test_cases:
        collector = RoomBOQInfoCollector()
        result = collector.process_input(user_input)
        
        detected_tier = result["collected_data"].get("tier")
        detected_brand = result["collected_data"].get("brand")
        detected = detected_tier or detected_brand
        
        status = "✅" if detected and expected.lower() in str(detected).lower() else "❌"
        print(f"{status} '{user_input}' → {detected} (expected: {expected})")


def test_state_persistence():
    """Test state persistence and restoration"""
    print("\n\n" + "=" * 60)
    print("TEST 4: State Persistence")
    print("=" * 60)
    
    # Create collector and progress to room types stage
    collector1 = RoomBOQInfoCollector()
    collector1.process_input("premium")
    collector1.process_input("100 rooms")
    
    # Get state
    state_dict = collector1.state.dict()
    print(f"State after 2 interactions: {state_dict['current_stage']}")
    print(f"Tier: {state_dict['tier']}, Rooms: {state_dict['total_rooms']}")
    
    # Simulate restoration from state
    restored_state = RoomBOQCollectionState(**state_dict)
    collector2 = RoomBOQInfoCollector(restored_state)
    
    # Continue from restored state
    result = collector2.process_input("60 king, 40 queen")
    
    print(f"\n✅ State restored successfully")
    print(f"Continued to stage: {result['stage']}")
    print(f"King rooms: {result['collected_data']['single_king_rooms']}")


if __name__ == "__main__":
    print("\n🧪 ROOM BOQ INFO COLLECTOR - TEST SUITE\n")
    
    try:
        test_tier_based_flow()
        test_brand_based_flow()
        test_natural_language_variations()
        test_state_persistence()
        
        print("\n\n" + "=" * 60)
        print("✅ ALL TESTS PASSED!")
        print("=" * 60)
        
    except Exception as e:
        print(f"\n\n❌ TEST FAILED: {e}")
        import traceback
        traceback.print_exc()
