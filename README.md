# MinerSlayer 🛡️

An open-source, lightweight security agent for detecting hidden crypto-miners and malware. MinerSlayer monitors system processes and network traffic to identify stealthy anomalies that traditional antiviruses might miss.

![MinerSlayer](https://img.shields.io/badge/Status-Active-success)
![Python](https://img.shields.io/badge/Python-3.12-blue)
![Flutter](https://img.shields.io/badge/Flutter-3.24.5-blue)

## Features

### 🔍 Stealth Process Watcher
- Scans all running processes using `psutil`
- Flags processes with high CPU usage (>40%) that may indicate mining activity
- Detects "Look-alike" processes (e.g., 'svchost32.exe' vs legitimate 'svchost.exe')
- Identifies disappearing processes (potential stalling behavior)

### 🌐 Network Anomaly Radar
- Uses `scapy` to sniff outbound connections
- Flags connections to known mining pool ports (e.g., 3333, 4444, 14444)
- Detects unusual outbound traffic to suspicious IP ranges
- Real-time network monitoring in a separate thread

### 🦠 VirusTotal Integration
- Calculates SHA-256 hash for suspicious processes
- Queries VirusTotal API to check if processes are flagged as malicious
- Identifies crypto-miner signatures

### 📊 Real-Time Dashboard
- **Cyberpunk-themed dark mode UI** built with Flutter
- **Bento Grid Layout** showing:
  - CPU Heatmap with top processes
  - Active Network Connections
  - Threat Score calculation
  - System Statistics
- Desktop notifications for high-risk activities
- Real-time updates every 2 seconds

## Tech Stack

### Backend
- **Python 3.12** - Core monitoring engine
- **psutil** - Process and system monitoring
- **scapy** - Network packet sniffing
- **Flask** - REST API server
- **VirusTotal API v3** - Hash checking

### Frontend
- **Flutter Desktop** - Cross-platform desktop application
- **Riverpod** - State management
- **HTTP** - API communication

## Quick Start

For detailed installation instructions, see [INSTALL.md](INSTALL.md).

**TL;DR:**
```bash
# Install Python dependencies
pip install -r requirements.txt

# Install Flutter dependencies
cd frontend && flutter pub get

# Start backend (in one terminal)
python backend/api_server.py

# Start frontend (in another terminal)
cd frontend && flutter run
```

## Installation

### Prerequisites
- Python 3.12+
- Flutter SDK 3.24+
- VirusTotal API Key (optional, for hash checking)

### Backend Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd "Miner Slayer"
```

2. Create a virtual environment (recommended):
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

3. Install Python dependencies:
```bash
pip install -r requirements.txt
```

4. Configure environment variables:
```bash
cp .env.example .env
# Edit .env and add your VirusTotal API key
```

5. Run the backend API server:
```bash
cd backend
python api_server.py
```

The API server will start on `http://localhost:5000`

### Frontend Setup

1. Navigate to the frontend directory:
```bash
cd frontend
```

2. Install Flutter dependencies:
```bash
flutter pub get
```

3. Run the Flutter desktop app:
```bash
flutter run -d windows  # or linux, macos
```

## Usage

1. **Start the backend**: Run `python backend/api_server.py`
2. **Start the frontend**: Run `flutter run` from the `frontend` directory
3. **Monitor your system**: The dashboard will display real-time threat analysis

### Standalone Backend Mode

You can also run the backend standalone for testing:
```bash
cd backend
python main.py
```

This will print status updates to the console every 30 seconds.

## Project Structure

```
Miner Slayer/
├── backend/
│   ├── __init__.py
│   ├── main.py                 # Main backend controller
│   ├── api_server.py           # Flask REST API server
│   ├── process_watcher.py      # Process monitoring logic
│   ├── network_radar.py        # Network sniffing logic
│   └── virustotal_checker.py   # VirusTotal API integration
├── frontend/
│   ├── lib/
│   │   ├── main.dart           # App entry point
│   │   ├── screens/            # UI screens
│   │   ├── widgets/            # Reusable widgets
│   │   ├── models/             # Data models
│   │   ├── services/           # API services
│   │   ├── providers/          # Riverpod providers
│   │   └── theme/              # Cyberpunk theme
│   └── pubspec.yaml
├── requirements.txt            # Python dependencies
├── .env.example               # Environment variables template
└── README.md
```

## API Endpoints

- `GET /api/status` - Get full dashboard data
- `GET /api/health` - Health check
- `GET /api/processes` - Get all processes
- `GET /api/suspicious` - Get suspicious processes and connections

## Threat Score Calculation

The threat score (0-100) is calculated based on:
- Number of suspicious processes (15 points each)
- Number of suspicious connections (10 points each)
- Maximum score capped at 100

## Security & Privacy

- **Local-first**: All processing happens locally on your machine
- **No data collection**: MinerSlayer doesn't send your data anywhere except VirusTotal (only for hash checking)
- **Open source**: Full transparency - review the code yourself

## Limitations

- Network sniffing requires administrator/root privileges on most systems
- VirusTotal API has rate limits (4 requests/minute for free tier)
- Some malware may evade detection - this is not a replacement for comprehensive antivirus

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source. See LICENSE file for details.

## Disclaimer

This tool is for educational and security research purposes. Use at your own risk. The authors are not responsible for any misuse or damage caused by this software.

---

**Built with ❤️ for cybersecurity enthusiasts**
