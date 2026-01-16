"""
VirusTotal API Integration - Checks file hashes against VirusTotal database.
"""

import requests
import time
from typing import Dict, Optional
import os
from dotenv import load_dotenv

load_dotenv()


class VirusTotalChecker:
    """Handles VirusTotal API interactions."""
    
    BASE_URL = "https://www.virustotal.com/api/v3"
    
    def __init__(self, api_key: Optional[str] = None):
        """
        Initialize VirusTotal checker.
        
        Args:
            api_key: VirusTotal API key (defaults to VIRUSTOTAL_API_KEY env var)
        """
        self.api_key = api_key or os.getenv('VIRUSTOTAL_API_KEY')
        self.session = requests.Session()
        if self.api_key:
            self.session.headers.update({
                'x-apikey': self.api_key
            })
        self.rate_limit_delay = 15  # Free tier: 4 requests per minute
    
    def check_hash(self, file_hash: str) -> Dict:
        """
        Check a file hash against VirusTotal.
        
        Args:
            file_hash: SHA-256 hash of the file
            
        Returns:
            Dictionary with scan results
        """
        if not self.api_key:
            return {
                'found': False,
                'error': 'VirusTotal API key not configured'
            }
        
        try:
            url = f"{self.BASE_URL}/files/{file_hash}"
            response = self.session.get(url)
            
            if response.status_code == 404:
                return {
                    'found': False,
                    'hash': file_hash,
                    'message': 'Hash not found in VirusTotal database'
                }
            elif response.status_code == 200:
                data = response.json()
                attributes = data.get('data', {}).get('attributes', {})
                
                stats = attributes.get('last_analysis_stats', {})
                malicious_count = stats.get('malicious', 0)
                suspicious_count = stats.get('suspicious', 0)
                total_scans = sum(stats.values())
                
                # Get category tags
                categories = attributes.get('popular_threat_category_votes', {})
                threat_names = attributes.get('popular_threat_names', [])
                
                # Check for miner-related tags
                is_miner = any(
                    'miner' in str(cat).lower() or 'mining' in str(cat).lower()
                    for cat in list(categories.keys()) + threat_names
                )
                
                result = {
                    'found': True,
                    'hash': file_hash,
                    'malicious': malicious_count,
                    'suspicious': suspicious_count,
                    'total_scans': total_scans,
                    'is_miner': is_miner,
                    'threat_names': threat_names[:5],  # Top 5 threat names
                    'reputation': attributes.get('reputation', 0),
                    'first_seen': attributes.get('first_submission_date', None),
                    'last_seen': attributes.get('last_submission_date', None)
                }
                
                return result
            else:
                return {
                    'found': False,
                    'error': f'API error: {response.status_code}',
                    'response': response.text
                }
                
        except requests.exceptions.RequestException as e:
            return {
                'found': False,
                'error': f'Request error: {str(e)}'
            }
        except Exception as e:
            return {
                'found': False,
                'error': f'Unexpected error: {str(e)}'
            }
    
    def submit_file(self, file_path: str) -> Dict:
        """
        Submit a file to VirusTotal for analysis.
        Note: This requires a file upload and is rate-limited.
        
        Args:
            file_path: Path to the file to submit
            
        Returns:
            Dictionary with submission result
        """
        if not self.api_key:
            return {
                'success': False,
                'error': 'VirusTotal API key not configured'
            }
        
        try:
            url = f"{self.BASE_URL}/files"
            with open(file_path, 'rb') as f:
                files = {'file': f}
                response = self.session.post(url, files=files)
            
            if response.status_code == 200:
                data = response.json()
                analysis_id = data.get('data', {}).get('id', '')
                return {
                    'success': True,
                    'analysis_id': analysis_id,
                    'message': 'File submitted successfully'
                }
            else:
                return {
                    'success': False,
                    'error': f'API error: {response.status_code}',
                    'response': response.text
                }
        except Exception as e:
            return {
                'success': False,
                'error': f'Error submitting file: {str(e)}'
            }
