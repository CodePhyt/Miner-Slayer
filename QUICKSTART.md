# MinerSlayer Quick Start Guide

Get up and running in 5 minutes!

## Step 1: Install Dependencies

**Python:**
```bash
pip install -r requirements.txt
```

**Flutter:**
```bash
cd frontend
flutter pub get
cd ..
```

## Step 2: (Optional) Add VirusTotal API Key

```bash
copy env.example .env
# Edit .env and add your VirusTotal API key
```

## Step 3: Start Backend

**Windows:**
- Double-click `start_backend.bat`

**Or manually:**
```bash
cd backend
python api_server.py
```

You should see:
```
============================================================
🛡️  MINERSLAYER - Crypto-Miner Detection System
============================================================
Starting MinerSlayer API server on http://localhost:5000
```

## Step 4: Start Frontend

**Windows:**
- Double-click `start_frontend.bat`

**Or manually:**
```bash
cd frontend
flutter run
```

## Step 5: View Dashboard

The Flutter app will open showing:
- **Threat Score** - Overall security rating
- **CPU Heatmap** - Top processes by CPU usage
- **System Stats** - CPU, Memory, Process count
- **Network Connections** - Active connections with mining pool detection
- **Suspicious Processes** - Flagged processes with details

## Testing

Run the test script to verify everything works:
```bash
python test_backend.py
```

## Troubleshooting

### "Network sniffer error" / "Permission denied"
- **Solution:** Run backend as Administrator (Windows) or with `sudo` (Linux/Mac)
- **Impact:** Network packet sniffing won't work, but connection monitoring still works

### "Cannot connect to backend API"
- **Solution:** Make sure backend is running on `http://localhost:5000`
- Check firewall settings

### Port 5000 already in use
- **Solution:** Edit `backend/api_server.py` and change the port

## What's Next?

- Read [README.md](README.md) for full documentation
- Read [INSTALL.md](INSTALL.md) for detailed installation guide
- Check [Roadmap.txt](Roadmap.txt) for upcoming features

---

**Need help?** Check the logs in the backend terminal for detailed error messages.
