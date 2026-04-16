#!/usr/bin/env python3
"""
Test script to check what the external Hugging Face API returns
"""

import requests
import json

def test_external_api():
    """Test the external Hugging Face API"""
    print("🧪 Testing External Hugging Face API")
    print("=" * 50)

    # Create a simple test image (we'll use a dummy file for testing)
    test_data = {
        "test": "This is a test to see API response format"
    }

    try:
        # Test GET request first
        print("🌐 Testing GET request to API endpoint...")
        response = requests.get("https://pravinpatil007-eye-disease-detection-api-new.hf.space/api/predict_simple", timeout=10)
        print(f"GET Status: {response.status_code}")
        print(f"GET Response: {response.text[:200]}...")

        # Test POST request with dummy data
        print("\n📤 Testing POST request...")
        headers = {'Content-Type': 'application/json'}
        response = requests.post(
            "https://pravinpatil007-eye-disease-detection-api-new.hf.space/api/predict_simple",
            json=test_data,
            headers=headers,
            timeout=10
        )
        print(f"POST Status: {response.status_code}")
        print(f"POST Response: {response.text[:500]}...")

        # Check if it's HTML error
        if "html" in response.text.lower():
            print("❌ API returned HTML error page")
        else:
            try:
                json_data = response.json()
                print(f"✅ JSON Response: {json_data}")
            except:
                print("❌ Response is not valid JSON")

    except requests.exceptions.RequestException as e:
        print(f"❌ Request failed: {e}")
    except Exception as e:
        print(f"❌ Test error: {e}")

if __name__ == "__main__":
    test_external_api()