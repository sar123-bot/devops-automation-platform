
from flask import Flask, jsonify
import os
import time

app = Flask(__name__)

START_TIME = time.time()

APP_NAME = os.getenv("APP_NAME", "DevOps API")
APP_VERSION = os.getenv("APP_VERSION", "1.0.0")
ENVIRONMENT = os.getenv("ENVIRONMENT", "development")

@app.route("/")
def home():
    return jsonify({
        "application": APP_NAME,
        "version": APP_VERSION,
        "environment": ENVIRONMENT,
        "message": "DevOps Platform is running!"
    })

@app.route("/health/live")
def liveness():
    return jsonify({
        "status": "alive"
    }), 200

@app.route("/health/ready")
def readiness():
    return jsonify({
        "status": "ready"
    }), 200

@app.route("/api/v1/info")
def information():
    return jsonify({
        "application": APP_NAME,
        "version": APP_VERSION,
        "environment": ENVIRONMENT,
        "uptime_seconds": round(time.time() - START_TIME, 2)
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
