"""
API Server for MinerSlayer - Provides REST API for Flutter frontend.
"""

from flask import Flask, jsonify
from flask_cors import CORS
from main import MinerSlayerBackend
import threading
import time

app = Flask(__name__)
CORS(app)  # Enable CORS for Flutter desktop app

# Global backend instance
backend = MinerSlayerBackend()
backend.start()


@app.route('/api/status', methods=['GET'])
def get_status():
    """Get current dashboard status."""
    return jsonify(backend.get_dashboard_data())


@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint."""
    return jsonify({'status': 'running', 'backend': 'active'})


@app.route('/api/processes', methods=['GET'])
def get_processes():
    """Get all processes."""
    processes = backend.process_watcher.get_all_processes()
    return jsonify({'processes': processes})


@app.route('/api/suspicious', methods=['GET'])
def get_suspicious():
    """Get suspicious processes and connections."""
    return jsonify({
        'processes': [
            {
                'pid': sp.pid,
                'name': sp.name,
                'cpu': sp.cpu_percent,
                'memory': sp.memory_percent,
                'reason': sp.reason,
                'detected_at': sp.detected_at
            }
            for sp in backend.process_watcher.suspicious_processes
        ],
        'connections': [
            {
                'src_ip': sc.src_ip,
                'dst_ip': sc.dst_ip,
                'dst_port': sc.dst_port,
                'protocol': sc.protocol,
                'reason': sc.reason
            }
            for sc in backend.network_radar.get_suspicious_connections()
        ]
    })


if __name__ == '__main__':
    print("=" * 60)
    print("🛡️  MINERSLAYER - Crypto-Miner Detection System")
    print("=" * 60)
    print("Starting MinerSlayer API server on http://localhost:5000")
    print("Press Ctrl+C to stop the server")
    print("=" * 60)
    try:
        app.run(host='localhost', port=5000, debug=False, threaded=True)
    except KeyboardInterrupt:
        print("\nShutting down backend...")
        backend.stop()
        print("Backend stopped.")
