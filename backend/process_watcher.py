"""
Stealth Process Watcher - Detects suspicious processes that may be crypto-miners or malware.
"""

import psutil
import time
import hashlib
import os
from typing import Dict, List, Optional, Set
from dataclasses import dataclass
from datetime import datetime


@dataclass
class SuspiciousProcess:
    """Data class for suspicious process information."""
    pid: int
    name: str
    cpu_percent: float
    memory_percent: float
    exe_path: str
    hash: Optional[str] = None
    reason: str = ""
    detected_at: str = ""


class ProcessWatcher:
    """Monitors processes for suspicious behavior."""
    
    # Known legitimate process names to check against look-alikes
    # Load from config if available, otherwise use defaults
    try:
        from config import LEGIT_PROCESSES, SUSPICIOUS_PATTERNS
    except ImportError:
        LEGIT_PROCESSES = {
            'svchost.exe', 'explorer.exe', 'winlogon.exe', 'csrss.exe',
            'services.exe', 'lsass.exe', 'dwm.exe', 'chrome.exe',
            'firefox.exe', 'msedge.exe', 'notepad.exe', 'taskmgr.exe',
            'System', 'Registry', 'smss.exe', 'conhost.exe'
        }
        SUSPICIOUS_PATTERNS = [
            'scvhost', 'svch0st', 'svhost', 'scvchost',
            'expl0rer', 'explorer1', 'iexplorer',
            'winl0gon', 'winlog0n'
        ]
    
    def __init__(self, cpu_threshold: float = 40.0):
        """
        Initialize the Process Watcher.
        
        Args:
            cpu_threshold: CPU usage percentage threshold (default: 40%)
        """
        self.cpu_threshold = cpu_threshold
        self.previous_processes: Set[int] = set()
        self.process_baseline: Dict[int, float] = {}
        self.suspicious_processes: List[SuspiciousProcess] = []
        
    def calculate_file_hash(self, file_path: str) -> Optional[str]:
        """
        Calculate SHA-256 hash of a file.
        
        Args:
            file_path: Path to the executable file
            
        Returns:
            SHA-256 hash as hex string, or None if file cannot be read
        """
        try:
            if not os.path.exists(file_path):
                return None
                
            sha256_hash = hashlib.sha256()
            with open(file_path, "rb") as f:
                # Read file in chunks to handle large files
                for byte_block in iter(lambda: f.read(4096), b""):
                    sha256_hash.update(byte_block)
            return sha256_hash.hexdigest()
        except (PermissionError, OSError) as e:
            print(f"Error calculating hash for {file_path}: {e}")
            return None
    
    def is_lookalike_process(self, process_name: str) -> bool:
        """
        Detect look-alike processes (e.g., 'svchost32.exe' vs 'svchost.exe').
        
        Args:
            process_name: Name of the process to check
            
        Returns:
            True if process appears to be a look-alike
        """
        process_lower = process_name.lower()
        
        # Check against known legitimate processes
        for legit in self.LEGIT_PROCESSES:
            legit_lower = legit.lower()
            # Check if it's similar but not exact (common malware tactic)
            if legit_lower in process_lower and process_lower != legit_lower:
                # Check for common variations
                variations = [
                    f"{legit_lower.replace('.exe', '')}32.exe",
                    f"{legit_lower.replace('.exe', '')}64.exe",
                    f"{legit_lower.replace('.exe', '')}.exe.exe",
                    f"{legit_lower.replace('.exe', '')}1.exe",
                ]
                if process_lower in variations:
                    return True
                    
        # Check for suspicious patterns
        for pattern in SUSPICIOUS_PATTERNS:
            if pattern in process_lower:
                return True
                
        return False
    
    def detect_disappearing_process(self, current_pids: Set[int]) -> Set[int]:
        """
        Detect processes that disappeared between scans (potential stalling behavior).
        
        Args:
            current_pids: Set of current process PIDs
            
        Returns:
            Set of PIDs that disappeared (were running before but not now)
        """
        disappeared = self.previous_processes - current_pids
        return disappeared
    
    def scan_processes(self) -> List[SuspiciousProcess]:
        """
        Scan all running processes for suspicious behavior.
        
        Returns:
            List of SuspiciousProcess objects
        """
        suspicious = []
        current_pids: Set[int] = set()
        
        try:
            for proc in psutil.process_iter(['pid', 'name', 'exe', 'cpu_percent', 'memory_percent']):
                try:
                    pid = proc.info['pid']
                    current_pids.add(pid)
                    
                    # Skip if we've already flagged this process
                    if any(sp.pid == pid for sp in self.suspicious_processes):
                        continue
                    
                    name = proc.info['name'] or 'unknown'
                    cpu = proc.info['cpu_percent'] or 0.0
                    memory = proc.info['memory_percent'] or 0.0
                    exe_path = proc.info['exe'] or ''
                    
                    reasons = []
                    
                    # Check 1: High CPU usage
                    if cpu > self.cpu_threshold:
                        reasons.append(f"High CPU usage: {cpu:.1f}%")
                    
                    # Check 2: Look-alike process detection
                    if self.is_lookalike_process(name):
                        reasons.append(f"Look-alike process: {name}")
                    
                    # Check 3: Unusual CPU spike (if we have baseline data)
                    if pid in self.process_baseline:
                        baseline_cpu = self.process_baseline[pid]
                        if cpu > baseline_cpu * 3 and cpu > 20:  # 3x increase and >20%
                            reasons.append(f"Unusual CPU spike: {baseline_cpu:.1f}% -> {cpu:.1f}%")
                    
                    # If any suspicious indicators, flag the process
                    if reasons:
                        hash_value = None
                        if exe_path:
                            hash_value = self.calculate_file_hash(exe_path)
                        
                        suspicious_proc = SuspiciousProcess(
                            pid=pid,
                            name=name,
                            cpu_percent=cpu,
                            memory_percent=memory,
                            exe_path=exe_path,
                            hash=hash_value,
                            reason="; ".join(reasons),
                            detected_at=datetime.now().isoformat()
                        )
                        suspicious.append(suspicious_proc)
                        self.suspicious_processes.append(suspicious_proc)
                    
                    # Update baseline
                    self.process_baseline[pid] = cpu
                    
                except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
                    # Process may have terminated or access denied
                    continue
            
            # Check for disappearing processes (stalling detection)
            disappeared = self.detect_disappearing_process(current_pids)
            if disappeared and len(disappeared) > 0:
                # Note: This is a simplified check - full implementation would
                # correlate with Task Manager opening events
                print(f"Warning: {len(disappeared)} processes disappeared")
            
            self.previous_processes = current_pids
            
        except Exception as e:
            print(f"Error scanning processes: {e}")
        
        return suspicious
    
    def get_all_processes(self) -> List[Dict]:
        """Get all current processes for dashboard display."""
        processes = []
        try:
            for proc in psutil.process_iter(['pid', 'name', 'cpu_percent', 'memory_percent', 'exe']):
                try:
                    processes.append({
                        'pid': proc.info['pid'],
                        'name': proc.info['name'] or 'unknown',
                        'cpu': proc.info['cpu_percent'] or 0.0,
                        'memory': proc.info['memory_percent'] or 0.0,
                        'exe': proc.info['exe'] or ''
                    })
                except (psutil.NoSuchProcess, psutil.AccessDenied):
                    continue
        except Exception as e:
            print(f"Error getting processes: {e}")
        return processes
