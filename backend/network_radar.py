"""
Network Anomaly Radar - Monitors network traffic for suspicious mining pool connections.
"""

import socket
from scapy.all import sniff, IP, TCP, UDP, ARP
from typing import Dict, List, Optional, Set
from dataclasses import dataclass
from datetime import datetime
import threading
import time

# Known mining pool ports
MINING_POOL_PORTS = {
    3333, 4444, 14444, 8080, 8888, 9999,
    3069, 4445, 7777, 8332, 8333, 9332,
    3334, 3335, 3336, 3337, 3338, 3339
}

# Suspicious IP ranges (placeholder - in production, use geoip database)
# These are example ranges - you'd want to check against known bad IPs
SUSPICIOUS_IP_RANGES = [
    # Add known malicious IP ranges here if needed
]


@dataclass
class SuspiciousConnection:
    """Data class for suspicious network connection."""
    src_ip: str
    dst_ip: str
    dst_port: int
    protocol: str
    reason: str
    detected_at: str
    packet_count: int = 1


class NetworkRadar:
    """Monitors network traffic for anomalies."""
    
    def __init__(self):
        """Initialize the Network Radar."""
        self.suspicious_connections: Dict[str, SuspiciousConnection] = {}
        self.is_sniffing = False
        self.sniffer_thread: Optional[threading.Thread] = None
        self.lock = threading.Lock()
        
    def _is_mining_pool_port(self, port: int) -> bool:
        """Check if port is a known mining pool port."""
        return port in MINING_POOL_PORTS
    
    def _is_suspicious_ip(self, ip: str) -> bool:
        """
        Check if IP is in suspicious ranges.
        In production, integrate with geoip database for better detection.
        """
        # Simplified check - in production, use proper geoip lookup
        return False  # Placeholder
    
    def _process_packet(self, packet):
        """Process a captured network packet."""
        try:
            if IP in packet:
                src_ip = packet[IP].src
                dst_ip = packet[IP].dst
                
                # Check TCP connections
                if TCP in packet:
                    dst_port = packet[TCP].dport
                    protocol = "TCP"
                # Check UDP connections
                elif UDP in packet:
                    dst_port = packet[UDP].dport
                    protocol = "UDP"
                else:
                    return
                
                reasons = []
                
                # Check 1: Mining pool port
                if self._is_mining_pool_port(dst_port):
                    reasons.append(f"Connection to known mining pool port: {dst_port}")
                
                # Check 2: Suspicious IP range
                if self._is_suspicious_ip(dst_ip):
                    reasons.append(f"Connection to suspicious IP: {dst_ip}")
                
                # If suspicious, record it
                if reasons:
                    connection_key = f"{src_ip}:{dst_ip}:{dst_port}:{protocol}"
                    
                    with self.lock:
                        if connection_key in self.suspicious_connections:
                            # Update existing connection
                            conn = self.suspicious_connections[connection_key]
                            conn.packet_count += 1
                        else:
                            # New suspicious connection
                            conn = SuspiciousConnection(
                                src_ip=src_ip,
                                dst_ip=dst_ip,
                                dst_port=dst_port,
                                protocol=protocol,
                                reason="; ".join(reasons),
                                detected_at=datetime.now().isoformat(),
                                packet_count=1
                            )
                            self.suspicious_connections[connection_key] = conn
                            
        except Exception as e:
            # Silently handle packet processing errors
            pass
    
    def start_sniffing(self, interface: Optional[str] = None):
        """
        Start network sniffing in a separate thread.
        
        Args:
            interface: Network interface to sniff on (None = all interfaces)
        
        Note: Requires administrator/root privileges for packet sniffing.
        """
        if self.is_sniffing:
            return
        
        self.is_sniffing = True
        
        def sniff_worker():
            try:
                # Sniff packets with a filter for outbound connections
                # Note: This requires admin/root privileges
                sniff(
                    iface=interface,
                    prn=self._process_packet,
                    stop_filter=lambda x: not self.is_sniffing,
                    store=False,  # Don't store packets to save memory
                    quiet=True  # Suppress scapy output
                )
            except PermissionError:
                print("⚠️  Warning: Network sniffing requires administrator privileges.")
                print("   Running in limited mode - monitoring active connections only.")
                self.is_sniffing = False
            except OSError as e:
                print(f"⚠️  Warning: Network interface error: {e}")
                print("   Running in limited mode - monitoring active connections only.")
                self.is_sniffing = False
            except Exception as e:
                print(f"⚠️  Network sniffer error: {e}")
                print("   Running in limited mode - monitoring active connections only.")
                self.is_sniffing = False
        
        self.sniffer_thread = threading.Thread(target=sniff_worker, daemon=True)
        self.sniffer_thread.start()
        if self.is_sniffing:
            print("✓ Network radar started (packet sniffing active)")
        else:
            print("✓ Network radar started (connection monitoring only)")
    
    def stop_sniffing(self):
        """Stop network sniffing."""
        self.is_sniffing = False
        if self.sniffer_thread:
            self.sniffer_thread.join(timeout=2)
        print("Network radar stopped")
    
    def get_suspicious_connections(self) -> List[SuspiciousConnection]:
        """Get list of suspicious connections."""
        with self.lock:
            return list(self.suspicious_connections.values())
    
    def get_active_connections(self) -> List[Dict]:
        """
        Get all active network connections for dashboard display.
        Also checks for suspicious mining pool connections.
        """
        connections = []
        try:
            import psutil
            for conn in psutil.net_connections(kind='inet'):
                try:
                    if conn.raddr:
                        dst_port = conn.raddr.port
                        # Check if connection is to a mining pool port
                        is_mining_port = self._is_mining_pool_port(dst_port)
                        
                        connections.append({
                            'laddr': f"{conn.laddr.ip}:{conn.laddr.port}" if conn.laddr else "N/A",
                            'raddr': f"{conn.raddr.ip}:{conn.raddr.port}" if conn.raddr else "N/A",
                            'status': conn.status,
                            'pid': conn.pid,
                            'is_suspicious': is_mining_port
                        })
                    else:
                        connections.append({
                            'laddr': f"{conn.laddr.ip}:{conn.laddr.port}" if conn.laddr else "N/A",
                            'raddr': "N/A",
                            'status': conn.status,
                            'pid': conn.pid,
                            'is_suspicious': False
                        })
                except (AttributeError, psutil.AccessDenied):
                    continue
        except psutil.AccessDenied:
            print("⚠️  Warning: Insufficient permissions to access network connections")
            print("   Run with administrator privileges for full network monitoring")
        except Exception as e:
            print(f"⚠️  Error getting connections: {e}")
        return connections
