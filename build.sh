#!/bin/bash

# Build script for CSM RunPod deployment
# This script builds the Docker image with proper HF_TOKEN handling

set -e

echo "🚀 Building CSM RunPod Docker image..."

# Check if HF_TOKEN is set
if [ -z "$HF_TOKEN" ]; then
    echo "❌ ERROR: HF_TOKEN environment variable is not set!"
    echo "Please set your Hugging Face token:"
    echo "export HF_TOKEN=your_token_here"
    echo ""
    echo "You can get a token from: https://huggingface.co/settings/tokens"
    exit 1
fi

echo "✅ HF_TOKEN is set (length: ${#HF_TOKEN})"

# Build the Docker image with HF_TOKEN as build argument
echo "🔨 Building Docker image with model pre-download..."

docker build \
    --build-arg HF_TOKEN="$HF_TOKEN" \
    --tag csm-runpod:latest \
    .

echo "✅ Docker image built successfully!"
echo ""
echo "📋 Next steps:"
echo "1. Test locally: docker run --rm -e HF_TOKEN=\"$HF_TOKEN\" csm-runpod:latest"
echo "2. Deploy to RunPod with HF_TOKEN set in environment variables"
echo ""
echo "💡 The model is now cached in the image, so cold starts will be fast!"
