"""
Configuration settings for MinerSlayer backend.
"""

# Process Monitoring
CPU_THRESHOLD = 40.0  # CPU percentage threshold for suspicious processes
HIGH_CPU_THRESHOLD = 70.0  # Very high CPU usage threshold

# Scanning intervals
PROCESS_SCAN_INTERVAL = 5  # seconds between process scans
DASHBOARD_UPDATE_INTERVAL = 2  # seconds between dashboard updates

# VirusTotal
VT_RATE_LIMIT_DELAY = 15  # seconds between VirusTotal API calls (free tier: 4/min)

# Network Monitoring
MINING_POOL_PORTS = {
    3333, 4444, 14444, 8080, 8888, 9999,
    3069, 4445, 7777, 8332, 8333, 9332,
    3334, 3335, 3336, 3337, 3338, 3339
}

# Threat Score Calculation
THREAT_SCORE_PROCESS_WEIGHT = 15  # Points per suspicious process
THREAT_SCORE_CONNECTION_WEIGHT = 10  # Points per suspicious connection
THREAT_SCORE_MAX = 100  # Maximum threat score

# API Server
API_HOST = 'localhost'
API_PORT = 5000

# Known legitimate process names
LEGIT_PROCESSES = {
    'svchost.exe', 'explorer.exe', 'winlogon.exe', 'csrss.exe',
    'services.exe', 'lsass.exe', 'dwm.exe', 'chrome.exe',
    'firefox.exe', 'msedge.exe', 'notepad.exe', 'taskmgr.exe',
    'System', 'Registry', 'smss.exe', 'conhost.exe'
}

# Suspicious process name patterns
SUSPICIOUS_PATTERNS = [
    'scvhost', 'svch0st', 'svhost', 'scvchost',
    'expl0rer', 'explorer1', 'iexplorer',
    'winl0gon', 'winlog0n', 'cmd.exe',
    'powershell.exe'  # PowerShell can be suspicious if running unexpected scripts
]
