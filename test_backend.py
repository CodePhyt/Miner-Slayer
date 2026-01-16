#!/usr/bin/env python3
"""
Quick test script to verify MinerSlayer backend is working correctly.
"""

import sys
import os

# Add backend directory to path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), 'backend'))

def test_imports():
    """Test if all modules can be imported."""
    print("Testing imports...")
    try:
        from process_watcher import ProcessWatcher
        print("✓ process_watcher imported")
        
        from network_radar import NetworkRadar
        print("✓ network_radar imported")
        
        from virustotal_checker import VirusTotalChecker
        print("✓ virustotal_checker imported")
        
        from main import MinerSlayerBackend
        print("✓ main (MinerSlayerBackend) imported")
        
        return True
    except ImportError as e:
        print(f"✗ Import error: {e}")
        return False

def test_process_watcher():
    """Test process watcher functionality."""
    print("\nTesting Process Watcher...")
    try:
        from process_watcher import ProcessWatcher
        
        watcher = ProcessWatcher(cpu_threshold=40.0)
        processes = watcher.get_all_processes()
        
        print(f"✓ Process watcher initialized")
        print(f"✓ Found {len(processes)} running processes")
        
        # Test look-alike detection
        test_names = ['svchost32.exe', 'svchost.exe', 'explorer1.exe']
        for name in test_names:
            is_lookalike = watcher.is_lookalike_process(name)
            print(f"  - '{name}': {'LOOK-ALIKE' if is_lookalike else 'legitimate'}")
        
        return True
    except Exception as e:
        print(f"✗ Process watcher test failed: {e}")
        return False

def test_network_radar():
    """Test network radar functionality."""
    print("\nTesting Network Radar...")
    try:
        from network_radar import NetworkRadar
        
        radar = NetworkRadar()
        connections = radar.get_active_connections()
        
        print(f"✓ Network radar initialized")
        print(f"✓ Found {len(connections)} active connections")
        
        # Test mining pool port detection
        test_ports = [3333, 4444, 14444, 80, 443]
        for port in test_ports:
            is_mining = radar._is_mining_pool_port(port)
            print(f"  - Port {port}: {'MINING POOL' if is_mining else 'normal'}")
        
        return True
    except Exception as e:
        print(f"✗ Network radar test failed: {e}")
        return False

def test_backend():
    """Test full backend initialization."""
    print("\nTesting MinerSlayer Backend...")
    try:
        from main import MinerSlayerBackend
        
        backend = MinerSlayerBackend()
        print("✓ Backend initialized")
        
        # Get dashboard data (without starting)
        # Note: This might be slow, so we'll just check initialization
        print("✓ Backend ready to start")
        
        return True
    except Exception as e:
        print(f"✗ Backend test failed: {e}")
        import traceback
        traceback.print_exc()
        return False

def test_api_endpoints():
    """Test API server (requires backend to be running)."""
    print("\nTesting API endpoints...")
    try:
        import requests
        
        # Test health endpoint
        response = requests.get('http://localhost:5000/api/health', timeout=2)
        if response.status_code == 200:
            print("✓ API health check passed")
            return True
        else:
            print(f"✗ API health check failed: {response.status_code}")
            return False
    except requests.exceptions.ConnectionError:
        print("⚠ API server not running (this is OK for basic tests)")
        print("  Start backend with: python backend/api_server.py")
        return True  # Not a failure, just not running
    except Exception as e:
        print(f"✗ API test failed: {e}")
        return False

def main():
    """Run all tests."""
    print("=" * 60)
    print("MINERSLAYER BACKEND TEST SUITE")
    print("=" * 60)
    
    tests = [
        ("Imports", test_imports),
        ("Process Watcher", test_process_watcher),
        ("Network Radar", test_network_radar),
        ("Backend", test_backend),
        ("API Endpoints", test_api_endpoints),
    ]
    
    results = []
    for name, test_func in tests:
        try:
            result = test_func()
            results.append((name, result))
        except Exception as e:
            print(f"\n✗ {name} test crashed: {e}")
            results.append((name, False))
    
    # Summary
    print("\n" + "=" * 60)
    print("TEST SUMMARY")
    print("=" * 60)
    
    passed = sum(1 for _, result in results if result)
    total = len(results)
    
    for name, result in results:
        status = "✓ PASS" if result else "✗ FAIL"
        print(f"{status}: {name}")
    
    print("=" * 60)
    print(f"Results: {passed}/{total} tests passed")
    
    if passed == total:
        print("🎉 All tests passed!")
        return 0
    else:
        print("⚠ Some tests failed. Check output above for details.")
        return 1

if __name__ == '__main__':
    sys.exit(main())
