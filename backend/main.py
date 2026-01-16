"""
MinerSlayer Backend - Main entry point for the security monitoring system.
"""

import time
import threading
from typing import Dict, List
from process_watcher import ProcessWatcher, SuspiciousProcess
from network_radar import NetworkRadar
from virustotal_checker import VirusTotalChecker
import json


class MinerSlayerBackend:
    """Main backend controller for MinerSlayer."""
    
    def __init__(self):
        """Initialize the MinerSlayer backend."""
        self.process_watcher = ProcessWatcher(cpu_threshold=40.0)
        self.network_radar = NetworkRadar()
        self.vt_checker = VirusTotalChecker()
        self.running = False
        self.monitor_thread: threading.Thread = None
        
    def start(self):
        """Start all monitoring services."""
        if self.running:
            return
        
        self.running = True
        
        # Start network radar in background
        self.network_radar.start_sniffing()
        
        # Start process monitoring in background
        def monitor_worker():
            while self.running:
                try:
                    # Scan processes every 5 seconds
                    suspicious = self.process_watcher.scan_processes()
                    
                    # Check suspicious processes with VirusTotal
                    for proc in suspicious:
                        if proc.hash:
                            print(f"Checking hash for {proc.name} (PID: {proc.pid})...")
                            vt_result = self.vt_checker.check_hash(proc.hash)
                            
                            if vt_result.get('found') and vt_result.get('malicious', 0) > 0:
                                print(f"⚠️  ALERT: {proc.name} flagged by VirusTotal!")
                                print(f"   Malicious: {vt_result['malicious']}, Suspicious: {vt_result['suspicious']}")
                                if vt_result.get('is_miner'):
                                    print(f"   🚨 CRYPTO MINER DETECTED!")
                            
                            # Rate limiting for VirusTotal API
                            time.sleep(self.vt_checker.rate_limit_delay)
                    
                    time.sleep(5)  # Wait before next scan
                    
                except Exception as e:
                    print(f"Error in monitor worker: {e}")
                    time.sleep(5)
        
        self.monitor_thread = threading.Thread(target=monitor_worker, daemon=True)
        self.monitor_thread.start()
        print("MinerSlayer backend started")
    
    def stop(self):
        """Stop all monitoring services."""
        self.running = False
        self.network_radar.stop_sniffing()
        if self.monitor_thread:
            self.monitor_thread.join(timeout=5)
        print("MinerSlayer backend stopped")
    
    def get_dashboard_data(self) -> Dict:
        """Get current dashboard data for the frontend."""
        processes = self.process_watcher.get_all_processes()
        suspicious_processes = self.process_watcher.suspicious_processes
        suspicious_connections = self.network_radar.get_suspicious_connections()
        active_connections = self.network_radar.get_active_connections()
        
        # Calculate threat score (0-100)
        threat_score = 0
        threat_score += len(suspicious_processes) * 15
        threat_score += len(suspicious_connections) * 10
        threat_score = min(100, threat_score)  # Cap at 100
        
        # Calculate CPU usage
        try:
            import psutil
            cpu_percent = psutil.cpu_percent(interval=0.1)
            memory_percent = psutil.virtual_memory().percent
        except:
            cpu_percent = 0
            memory_percent = 0
        
        return {
            'threat_score': threat_score,
            'cpu_percent': cpu_percent,
            'memory_percent': memory_percent,
            'total_processes': len(processes),
            'suspicious_processes': [
                {
                    'pid': sp.pid,
                    'name': sp.name,
                    'cpu': sp.cpu_percent,
                    'memory': sp.memory_percent,
                    'reason': sp.reason,
                    'detected_at': sp.detected_at,
                    'hash': sp.hash
                }
                for sp in suspicious_processes
            ],
            'suspicious_connections': [
                {
                    'src_ip': sc.src_ip,
                    'dst_ip': sc.dst_ip,
                    'dst_port': sc.dst_port,
                    'protocol': sc.protocol,
                    'reason': sc.reason,
                    'packet_count': sc.packet_count,
                    'detected_at': sc.detected_at
                }
                for sc in suspicious_connections
            ],
            'active_connections': active_connections[:50],  # Limit to 50 for display
            'processes': processes[:100]  # Limit to 100 for display
        }
    
    def get_json_status(self) -> str:
        """Get dashboard data as JSON string."""
        return json.dumps(self.get_dashboard_data(), indent=2)


if __name__ == "__main__":
    # For testing/standalone operation
    backend = MinerSlayerBackend()
    
    try:
        backend.start()
        print("MinerSlayer is running. Press Ctrl+C to stop.")
        
        # Keep running
        while True:
            time.sleep(1)
            # Print status every 30 seconds
            if int(time.time()) % 30 == 0:
                data = backend.get_dashboard_data()
                print(f"\n=== Status ===")
                print(f"Threat Score: {data['threat_score']}")
                print(f"Suspicious Processes: {len(data['suspicious_processes'])}")
                print(f"Suspicious Connections: {len(data['suspicious_connections'])}")
                
    except KeyboardInterrupt:
        print("\nShutting down...")
        backend.stop()
