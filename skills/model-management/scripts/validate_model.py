#!/usr/bin/env python3
"""
Model Validation Script
Validates GGUF model files for integrity and compatibility.

Usage:
    python validate_model.py <model_path> [--verbose]
"""

import sys
import os
import hashlib
import struct
import argparse
from pathlib import Path

# GGUF Magic number
GGUF_MAGIC = 0x46554747  # "GGUF" in little endian

def read_gguf_header(file_path: str) -> dict:
    """Read and parse GGUF file header."""
    with open(file_path, 'rb') as f:
        # Read magic number (4 bytes)
        magic = struct.unpack('<I', f.read(4))[0]
        if magic != GGUF_MAGIC:
            raise ValueError(f"Invalid GGUF magic number: {hex(magic)}")

        # Read version (4 bytes)
        version = struct.unpack('<I', f.read(4))[0]

        # Read tensor count (8 bytes)
        tensor_count = struct.unpack('<Q', f.read(8))[0]

        # Read metadata kv count (8 bytes)
        metadata_kv_count = struct.unpack('<Q', f.read(8))[0]

        return {
            'magic': hex(magic),
            'version': version,
            'tensor_count': tensor_count,
            'metadata_kv_count': metadata_kv_count,
        }

def calculate_checksum(file_path: str) -> str:
    """Calculate SHA256 checksum of file."""
    sha256_hash = hashlib.sha256()
    with open(file_path, 'rb') as f:
        for byte_block in iter(lambda: f.read(4096), b''):
            sha256_hash.update(byte_block)
    return sha256_hash.hexdigest()

def get_file_size(file_path: str) -> tuple:
    """Get file size in bytes and human-readable format."""
    size_bytes = os.path.getsize(file_path)

    # Convert to human-readable
    for unit in ['B', 'KB', 'MB', 'GB', 'TB']:
        if size_bytes < 1024:
            return size_bytes, f"{size_bytes:.2f} {unit}"
        size_bytes /= 1024

    return size_bytes, f"{size_bytes:.2f} PB"

def estimate_ram_requirement(file_path: str) -> int:
    """Estimate RAM requirement in MB based on file size."""
    size_bytes = os.path.getsize(file_path)
    # Rule of thumb: model needs ~1.2x its file size in RAM
    ram_bytes = size_bytes * 1.2
    return int(ram_bytes / (1024 * 1024))

def validate_model(file_path: str, verbose: bool = False) -> dict:
    """Validate a GGUF model file."""
    results = {
        'valid': False,
        'errors': [],
        'warnings': [],
        'info': {}
    }

    path = Path(file_path)

    # Check file exists
    if not path.exists():
        results['errors'].append(f"File not found: {file_path}")
        return results

    # Check file extension
    if path.suffix.lower() != '.gguf':
        results['warnings'].append(f"Unexpected file extension: {path.suffix}")

    # Get file size
    size_bytes, size_human = get_file_size(file_path)
    results['info']['file_size_bytes'] = size_bytes
    results['info']['file_size_human'] = size_human

    # Check minimum size (GGUF header is at least 24 bytes)
    if size_bytes < 24:
        results['errors'].append("File too small to be valid GGUF")
        return results

    # Parse GGUF header
    try:
        header = read_gguf_header(file_path)
        results['info']['gguf_version'] = header['version']
        results['info']['tensor_count'] = header['tensor_count']
        results['info']['metadata_count'] = header['metadata_kv_count']

        if verbose:
            print(f"GGUF Version: {header['version']}")
            print(f"Tensor Count: {header['tensor_count']}")
            print(f"Metadata KV Count: {header['metadata_kv_count']}")

    except ValueError as e:
        results['errors'].append(str(e))
        return results
    except Exception as e:
        results['errors'].append(f"Failed to read header: {str(e)}")
        return results

    # Check GGUF version
    if header['version'] < 2:
        results['warnings'].append(f"Old GGUF version {header['version']}, may have compatibility issues")

    # Estimate RAM requirement
    ram_mb = estimate_ram_requirement(file_path)
    results['info']['estimated_ram_mb'] = ram_mb

    if verbose:
        print(f"Estimated RAM: {ram_mb} MB")

    # Calculate checksum
    if verbose:
        print("Calculating checksum...")
    checksum = calculate_checksum(file_path)
    results['info']['sha256'] = checksum

    if verbose:
        print(f"SHA256: {checksum}")

    # If we got here without errors, model is valid
    if not results['errors']:
        results['valid'] = True

    return results

def main():
    parser = argparse.ArgumentParser(description='Validate GGUF model files')
    parser.add_argument('model_path', help='Path to the GGUF model file')
    parser.add_argument('--verbose', '-v', action='store_true', help='Verbose output')
    parser.add_argument('--json', action='store_true', help='Output as JSON')

    args = parser.parse_args()

    print(f"🔍 Validating model: {args.model_path}")
    print("-" * 50)

    results = validate_model(args.model_path, args.verbose)

    if args.json:
        import json
        print(json.dumps(results, indent=2))
    else:
        if results['valid']:
            print("✅ Model is valid!")
            print(f"   Size: {results['info']['file_size_human']}")
            print(f"   Estimated RAM: {results['info']['estimated_ram_mb']} MB")
            print(f"   SHA256: {results['info']['sha256'][:16]}...")
        else:
            print("❌ Model validation failed!")
            for error in results['errors']:
                print(f"   Error: {error}")

        if results['warnings']:
            print("\n⚠️ Warnings:")
            for warning in results['warnings']:
                print(f"   {warning}")

    sys.exit(0 if results['valid'] else 1)

if __name__ == '__main__':
    main()
