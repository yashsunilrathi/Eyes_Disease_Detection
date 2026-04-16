#!/usr/bin/env python3
"""
Test script for the local predictor service
"""

import requests
import time
import sys

def test_local_predictor():
    """Test the local predictor service"""
    print("🧪 Testing Local Predictor Service")
    print("=" * 40)

    # Wait for service to start
    print("⏳ Waiting for service to start...")
    time.sleep(5)

    try:
        # Test health endpoint
        print("🏥 Testing health endpoint...")
        response = requests.get("http://localhost:8000/", timeout=10)
        if response.status_code == 200:
            print("✅ Health check passed")
            print(f"   Response: {response.json()}")
        else:
            print(f"❌ Health check failed: {response.status_code}")
            return False

        # Test prediction endpoint (without image)
        print("🔍 Testing prediction endpoint...")
        # Create a simple test image in memory
        from PIL import Image
        import io

        # Create a simple test image (red circle to simulate retina)
        img = Image.new('RGB', (256, 256), color='black')
        # Draw a red circle in center
        from PIL import ImageDraw
        draw = ImageDraw.Draw(img)
        draw.ellipse([64, 64, 192, 192], fill='red')

        # Convert to bytes
        img_bytes = io.BytesIO()
        img.save(img_bytes, format='PNG')
        img_bytes.seek(0)

        # Send to prediction endpoint
        files = {'image': ('test.png', img_bytes, 'image/png')}
        response = requests.post("http://localhost:8000/predict", files=files, timeout=30)

        if response.status_code == 200:
            result = response.json()
            print("✅ Prediction test passed")
            print(f"   Disease: {result.get('disease')}")
            print(f"   Confidence: {result.get('confidence')}")
            return True
        else:
            print(f"❌ Prediction test failed: {response.status_code}")
            print(f"   Response: {response.text}")
            return False

    except requests.exceptions.RequestException as e:
        print(f"❌ Connection error: {e}")
        return False
    except Exception as e:
        print(f"❌ Test error: {e}")
        return False

if __name__ == "__main__":
    success = test_local_predictor()
    if success:
        print("\n🎉 All tests passed! Local predictor is working.")
        sys.exit(0)
    else:
        print("\n💥 Tests failed. Check the service logs.")
        sys.exit(1)