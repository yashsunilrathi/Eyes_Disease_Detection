#!/usr/bin/env python3
"""
Local Eye Disease Prediction Service
Run this script to start the local prediction service as a fallback for the Hugging Face API.
"""

import subprocess
import sys
import os

def install_dependencies():
    """Install required Python packages"""
    print("📦 Installing dependencies...")
    try:
        subprocess.check_call([sys.executable, "-m", "pip", "install", "-r", "requirements.txt"])
        print("✅ Dependencies installed successfully")
    except subprocess.CalledProcessError as e:
        print(f"❌ Failed to install dependencies: {e}")
        return False
    return True

def start_local_predictor():
    """Start the local prediction service"""
    print("🚀 Starting local prediction service on port 8000...")
    try:
        subprocess.run([sys.executable, "local_predictor.py"], check=True)
    except subprocess.CalledProcessError as e:
        print(f"❌ Failed to start local predictor: {e}")
        return False
    except KeyboardInterrupt:
        print("\n🛑 Local predictor stopped")
    return True

if __name__ == "__main__":
    print("🏥 OcuNova Local Prediction Service")
    print("=" * 40)

    # Check if requirements.txt exists
    if not os.path.exists("requirements.txt"):
        print("❌ requirements.txt not found. Please ensure you're in the correct directory.")
        sys.exit(1)

    # Install dependencies
    if not install_dependencies():
        sys.exit(1)

    # Start the service
    start_local_predictor()