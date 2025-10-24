#!/usr/bin/env python3
"""
Local test script for the CSM handler.
This allows you to test the handler locally before deploying to RunPod.
"""

import os
import json
from handler import handler

def test_handler():
    """Test the handler with a sample input."""
    
    # Check if HF_TOKEN is set
    hf_token = os.getenv("HF_TOKEN")
    if not hf_token:
        print("WARNING: HF_TOKEN not set. Set it with: export HF_TOKEN=your_token_here")
        print("The model download may fail if it requires authentication.")
    else:
        print(f"HF_TOKEN is set (length: {len(hf_token)})")
    
    # Test input
    test_job = {
        "input": {
            "text": "Hello, this is a test of the CSM model.",
            "speaker": "0"
        }
    }
    
    print("\nTesting handler with input:")
    print(json.dumps(test_job, indent=2))
    print("\n" + "="*50)
    
    try:
        result = handler(test_job)
        print("\nHandler result:")
        print(f"Sampling rate: {result.get('sampling_rate')}")
        print(f"Audio base64 length: {len(result.get('audio_base64', ''))}")
        
        if 'error' in result:
            print(f"Error: {result['error']}")
        else:
            print("✅ Handler executed successfully!")
            
    except Exception as e:
        print(f"❌ Handler failed with error: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    test_handler()
