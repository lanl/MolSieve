import sys

required = ["numpy", "cython", "mpi4py"]
missing = []

for pkg in required:
    try:
        __import__(pkg)
    except ImportError:
        missing.append(pkg)

if missing:
    print("ERROR: Missing required Python packages:")
    for m in missing:
        print(f"  - {m}")
    print("\nRun: uv sync")
    sys.exit(1)

print("All required Python packages are installed.")
