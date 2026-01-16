# MinerSlayer Installation Guide

## Quick Start

### Step 1: Install Python Dependencies

```bash
pip install -r requirements.txt
```

**Note:** If you encounter permission errors, you may need to use:
```bash
pip install --user -r requirements.txt
```

### Step 2: Install Flutter Dependencies

```bash
cd frontend
flutter pub get
```

### Step 3: Configure VirusTotal (Optional)

1. Get a free API key from [VirusTotal](https://www.virustotal.com/gui/join-us)
2. Copy `env.example` to `.env`:
   ```bash
   copy env.example .env
   ```
3. Edit `.env` and add your API key:
   ```
   VIRUSTOTAL_API_KEY=your_actual_api_key_here
   ```

**Note:** VirusTotal API is optional. MinerSlayer will work without it, but hash checking for suspicious processes won't be available.

### Step 4: Run MinerSlayer

#### Option A: Use Startup Scripts (Windows)

1. **Start Backend:**
   - Double-click `start_backend.bat` OR
   - Run: `python backend/api_server.py`

2. **Start Frontend:**
   - Double-click `start_frontend.bat` OR
   - Run: `cd frontend && flutter run`

#### Option B: Manual Start

**Terminal 1 - Backend:**
```bash
cd backend
python api_server.py
```

**Terminal 2 - Frontend:**
```bash
cd frontend
flutter run -d windows  # or linux, macos
```

## Troubleshooting

### Network Sniffing Requires Admin Privileges

**Windows:**
- Right-click PowerShell/Command Prompt and select "Run as Administrator"
- Then run the backend: `python backend/api_server.py`

**Linux/Mac:**
- Run with sudo: `sudo python backend/api_server.py`
- Or use: `sudo -E python backend/api_server.py` (preserves environment variables)

**Note:** Without admin privileges, network packet sniffing won't work, but MinerSlayer will still:
- Monitor processes
- Monitor active connections (via psutil)
- Check hashes with VirusTotal
- Display threat scores

### Scapy Installation Issues

If you encounter issues installing `scapy`:

**Windows:**
```bash
pip install --upgrade pip
pip install scapy
```

**Linux:**
```bash
sudo apt-get install python3-dev libpcap-dev
pip install scapy
```

**Mac:**
```bash
brew install libpcap
pip install scapy
```

### Flask/CORS Errors

If you see CORS errors:
- Make sure `flask-cors` is installed: `pip install flask-cors`
- Check that the backend is running on `http://localhost:5000`

### Flutter Build Errors

If Flutter fails to build:
```bash
cd frontend
flutter clean
flutter pub get
flutter run
```

### Port Already in Use

If port 5000 is already in use:
1. Edit `backend/api_server.py`
2. Change `port=5000` to another port (e.g., `port=5001`)
3. Update `frontend/lib/services/api_service.dart` to match the new port

## System Requirements

- **Python:** 3.12 or higher
- **Flutter:** 3.24 or higher
- **RAM:** 2GB minimum (4GB recommended)
- **Permissions:** Administrator/root for full network monitoring
- **Network:** Internet connection for VirusTotal API (optional)

## Verification

After installation, verify everything works:

1. **Check Backend:**
   ```bash
   curl http://localhost:5000/api/health
   ```
   Should return: `{"status": "running", "backend": "active"}`

2. **Check Frontend:**
   - The Flutter app should launch and show the dashboard
   - You should see real-time process monitoring

3. **Check Network Monitoring:**
   - If running as admin, you'll see "Network radar started (packet sniffing active)"
   - Otherwise, you'll see "Network radar started (connection monitoring only)"

## Next Steps

- Review the `README.md` for feature documentation
- Check `Roadmap.txt` for planned features
- Customize CPU threshold in `backend/main.py` (default: 40%)
