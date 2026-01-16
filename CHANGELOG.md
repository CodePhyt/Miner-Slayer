# MinerSlayer Changelog

## [1.0.0] - 2024

### Added
- ✨ **Stealth Process Watcher** - Detects high CPU usage, look-alike processes, and suspicious behavior
- ✨ **Network Anomaly Radar** - Monitors network traffic for mining pool connections
- ✨ **VirusTotal Integration** - SHA-256 hash checking for suspicious processes
- ✨ **Real-Time Dashboard** - Cyberpunk-themed Flutter desktop UI with bento grid layout
- ✨ **Desktop Notifications** - Alerts for high-risk threats and suspicious activities
- ✨ **Threat Score System** - Calculates overall security rating (0-100)
- ✨ **Configuration System** - Centralized config file for easy customization
- ✨ **Error Handling** - Graceful degradation when admin privileges unavailable
- ✨ **Test Suite** - Backend testing script for verification
- ✨ **Documentation** - Comprehensive README, INSTALL, and QUICKSTART guides

### Features

#### Backend
- Process monitoring with psutil
- Network packet sniffing with scapy (requires admin privileges)
- Connection monitoring via psutil (works without admin)
- Look-alike process detection (e.g., svchost32.exe vs svchost.exe)
- CPU spike detection with baseline tracking
- Mining pool port detection (3333, 4444, 14444, etc.)
- VirusTotal API v3 integration
- Flask REST API server
- Multi-threaded monitoring

#### Frontend
- Dark cyberpunk theme
- Bento grid dashboard layout
- Threat score visualization
- CPU heatmap with top processes
- System statistics (CPU, Memory, Process count)
- Active network connections display
- Suspicious processes list
- Real-time updates (2-second intervals)
- Desktop notifications for threats
- Riverpod state management

### Technical Stack
- **Backend**: Python 3.12, psutil, scapy, Flask, VirusTotal API
- **Frontend**: Flutter Desktop, Riverpod, HTTP client
- **Architecture**: REST API communication between frontend and backend

### Documentation
- README.md - Project overview and features
- INSTALL.md - Detailed installation guide
- QUICKSTART.md - 5-minute quick start guide
- Roadmap.txt - Future features and improvements

### Configuration
- CPU threshold: 40% (configurable)
- Process scan interval: 5 seconds
- Dashboard update interval: 2 seconds
- VirusTotal rate limit: 15 seconds between calls

### Known Limitations
- Network packet sniffing requires administrator/root privileges
- VirusTotal free tier: 4 requests per minute
- Some advanced evasion techniques may not be detected

### Security & Privacy
- Local-first: All processing happens locally
- No data collection: Only VirusTotal API calls (hash checking only)
- Open source: Full code transparency

---

**Note**: This is the initial release. Future versions will include additional detection methods, improved UI, and enhanced threat intelligence.
