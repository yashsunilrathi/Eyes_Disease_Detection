from flask import Flask, request, jsonify
from PIL import Image
import numpy as np

app = Flask(__name__)

@app.route('/predict', methods=['POST'])
def predict():
    file = request.files.get('image')

    if not file:
        return jsonify({"error": "No image provided"}), 400

    img = Image.open(file).convert("RGB").resize((224, 224))
    img_array = np.array(img) / 255.0

    # 🧠 Heuristic retina validation using color, border, and vessel-like structure cues
    gray = np.dot(img_array[..., :3], [0.2989, 0.5870, 0.1140])
    height, width = gray.shape

    # Estimate border brightness versus interior brightness
    margin = 20
    border_pixels = np.concatenate([
        gray[:margin, :].ravel(),
        gray[-margin:, :].ravel(),
        gray[:, :margin].ravel(),
        gray[:, -margin:].ravel(),
    ])
    border_brightness = border_pixels.mean()

    center_mask = np.zeros_like(gray, dtype=bool)
    y, x = np.ogrid[:height, :width]
    radius = min(height, width) * 0.42
    center_mask[(x - width / 2) ** 2 + (y - height / 2) ** 2 <= radius ** 2] = True
    center_brightness = gray[center_mask].mean()

    # Vessel-like texture / edge strength
    dy = np.abs(np.diff(gray, axis=0))
    dx = np.abs(np.diff(gray, axis=1))
    edge_strength = float(np.concatenate([dy.ravel(), dx.ravel()]).mean())

    red_mean = float(img_array[..., 0].mean())
    green_mean = float(img_array[..., 1].mean())
    blue_mean = float(img_array[..., 2].mean())

    brightness_diff = center_brightness - border_brightness
    red_ratio = red_mean / max(green_mean, 1e-6)
    green_ratio = green_mean / max(blue_mean, 1e-6)

    infrared_like = bool(red_ratio >= 0.9 and green_ratio >= 0.85)
    circular_fundus = bool(brightness_diff > 0.03 and center_brightness > 0.14 and border_brightness < 0.50)
    vessel_pattern = bool(edge_strength > 0.008)

    is_retinal = bool(circular_fundus and infrared_like and (vessel_pattern or brightness_diff > 0.08))
    confidence = 0.90 if is_retinal else 0.35
    reason = (
        "Detected circular fundus pattern and vessel-like structures."
        if is_retinal
        else "Image does not resemble retinal fundus."
    )

    result = {
        "isRetinal": is_retinal,
        "confidence": float(confidence),
        "reason": reason,
    }

    return jsonify(result)

@app.route('/', methods=['GET'])
def index():
    return jsonify({
        "message": "OcuNova backend is running.",
        "usage": "Send a POST request to /predict with form-data key 'image'."
    })

@app.route('/predict', methods=['GET'])
def predict_info():
    return jsonify({
        "message": "Use POST /predict with form-data key 'image' to classify retinal images."
    })

if __name__ == "__main__":
    app.run(debug=True, port=5000)