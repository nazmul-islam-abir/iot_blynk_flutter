# esp32_simulator.py - Run this on your computer
from flask import Flask, jsonify, request
from flask_cors import CORS
import random
import socket

app = Flask(__name__)
CORS(app)  # Enable CORS for Flutter app

DEVICE_ID = "DEVICE_WSVUAH"
DEVICE_PASS = "PASS_7Q9K3S"

device_data = {
    "temp": 25.5,
    "humidity": 65.0,
    "led": False
}

@app.route('/auth', methods=['GET', 'OPTIONS'])
def auth():
    if request.method == 'OPTIONS':
        return '', 200
    return jsonify({
        "id": DEVICE_ID,
        "pass": DEVICE_PASS
    })

@app.route('/data', methods=['GET', 'OPTIONS'])
def get_data():
    if request.method == 'OPTIONS':
        return '', 200
    # Simulate changing sensor data
    device_data["temp"] = 20 + random.random() * 15
    device_data["humidity"] = 40 + random.random() * 40
    return jsonify({
        "temp": round(device_data["temp"], 1),
        "humidity": round(device_data["humidity"], 1),
        "led": 1 if device_data["led"] else 0
    })

@app.route('/led/on', methods=['GET', 'OPTIONS'])
def led_on():
    if request.method == 'OPTIONS':
        return '', 200
    device_data["led"] = True
    print("🔆 LED turned ON")
    return jsonify({"status": "ok"})

@app.route('/led/off', methods=['GET', 'OPTIONS'])
def led_off():
    if request.method == 'OPTIONS':
        return '', 200
    device_data["led"] = False
    print("💡 LED turned OFF")
    return jsonify({"status": "ok"})

if __name__ == '__main__':
    print("\n" + "="*50)
    print("ESP32 SIMULATOR RUNNING")
    print("="*50)
    print(f"Device ID: {DEVICE_ID}")
    print(f"Password: {DEVICE_PASS}")
    print(f"\n📡 Connect your Flutter app to:")
    print(f"   http://192.168.0.167:5000")
    print(f"   http://localhost:5000")
    print("\n✅ Make sure your phone is on the SAME WiFi (Nazmul's House)")
    print("="*50 + "\n")
    
    app.run(host='0.0.0.0', port=5000, debug=False)