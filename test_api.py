import requests

# Test the external prediction API
url = 'https://pravinpatil007-eye-disease-detection-api-new.hf.space/api/predict_simple'

print("Testing external prediction API...")

# First try GET
try:
    r = requests.get(url, timeout=10)
    print(f"GET status: {r.status_code}")
    print(f"Content-Type: {r.headers.get('content-type')}")
    print(f"Response length: {len(r.text)}")
    print(f"Response preview: {r.text[:300]}")
except Exception as e:
    print(f"GET error: {type(e).__name__}: {e}")

# Now try POST with empty form data
print("\nTesting POST with empty form data...")
try:
    r = requests.post(url, timeout=10)
    print(f"POST status: {r.status_code}")
    print(f"Content-Type: {r.headers.get('content-type')}")
    print(f"Response length: {len(r.text)}")
    print(f"Response preview: {r.text[:300]}")
except Exception as e:
    print(f"POST error: {type(e).__name__}: {e}")