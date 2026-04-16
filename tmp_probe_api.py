import requests

url = 'https://pravinpatil007-eye-disease-detection-api-new.hf.space/api/predict_simple'
try:
    r = requests.get(url, timeout=15)
    print('STATUS', r.status_code)
    print('CONTENT_TYPE', r.headers.get('content-type'))
    print('BODY_PREFIX', r.text[:400])
except Exception as e:
    print('ERROR', type(e).__name__, str(e))
