#!/bin/bash
exec python3.12 -m uvicorn main:app --host 0.0.0.0 --port "${AWS_LWA_PORT:-8000}"
