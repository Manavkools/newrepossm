# Dockerfile - csm-runpod
FROM python:3.10-slim

ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /app

# System deps needed for audio libs and building some wheels
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential \
      libsndfile1 \
      git \
      curl \
      ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# copy requirements (adjust as needed)
COPY requirements.txt .

# ensure modern pip/wheel
RUN python -m pip install --upgrade pip setuptools wheel

# Install Python deps (no-cache to reduce image size)
RUN pip install --no-cache-dir -r requirements.txt

# Optional cache locations for huggingface
ENV HF_HOME=/workspace/.cache/huggingface
ENV TRANSFORMERS_CACHE=/workspace/.cache/huggingface
ENV TOKENIZERS_PARALLELISM=false
ENV PYTHONUNBUFFERED=1

# Pass Hugging Face token at build time to pre-download model into image
# This is crucial for serverless deployments to avoid cold start delays
ARG HF_TOKEN
ENV HF_TOKEN=${HF_TOKEN}
ENV HUGGING_FACE_HUB_TOKEN=${HF_TOKEN}

# Pre-download the model during build to cache it in the image
# This prevents long cold starts in serverless deployments
RUN python3 - <<'PYCODE' || true
import os, traceback
from huggingface_hub import login
from transformers import AutoProcessor
MODEL = os.getenv("MODEL_NAME", "sesame/csm-1b")
hf_token = os.getenv("HF_TOKEN")

print(f"[build] Starting model pre-download for {MODEL}")

try:
    if hf_token:
        print("[build] HF_TOKEN provided, authenticating...")
        login(token=hf_token)
        print("[build] Authentication successful")
    else:
        print("[build] No HF_TOKEN provided - attempting public access")
        print("[build] WARNING: This may fail if the model requires authentication")

    print(f"[build] Downloading processor for {MODEL}...")
    processor = AutoProcessor.from_pretrained(MODEL, use_auth_token=hf_token)
    print("[build] Processor downloaded successfully")

    print(f"[build] Downloading model {MODEL}...")
    # Try to import CSM model class
    try:
        from transformers import CsmForConditionalGeneration
        model = CsmForConditionalGeneration.from_pretrained(MODEL, use_auth_token=hf_token)
        print("[build] CSM model downloaded successfully")
    except ImportError:
        print("[build] CsmForConditionalGeneration not available, using AutoModel")
        from transformers import AutoModelForConditionalGeneration
        model = AutoModelForConditionalGeneration.from_pretrained(MODEL, use_auth_token=hf_token)
        print("[build] AutoModel downloaded successfully")
    
    print("[build] Model pre-download completed successfully!")
    
except Exception as e:
    print(f"[build] Model pre-download failed: {e}")
    print("[build] This is OK - model will be downloaded at runtime")
    traceback.print_exc()
    # Don't fail the build - let runtime handle it
PYCODE

# Copy handler last (so install steps cached earlier)
COPY handler.py .

# Default runtime command - RunPod runs container and hits /run endpoint via runpod.serverless.start
CMD ["python", "handler.py"]
