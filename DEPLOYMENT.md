# CSM RunPod Deployment Guide

This guide explains how to deploy the CSM model to RunPod with proper model caching to avoid cold start delays.

## 🚨 Important: Model Download Strategy

**The model is now pre-downloaded during Docker build time**, which means:
- ✅ **Fast cold starts** (seconds instead of minutes)
- ✅ **Lower costs** (no extended container runtime)
- ✅ **Better user experience** (quick response times)
- ✅ **No timeout issues**

## 🔧 Build Process

### 1. Set up your Hugging Face token

```bash
export HF_TOKEN=your_huggingface_token_here
```

Get your token from: https://huggingface.co/settings/tokens

### 2. Build the Docker image

```bash
# Make the build script executable
chmod +x build.sh

# Build with model pre-download
./build.sh
```

Or build manually:
```bash
docker build --build-arg HF_TOKEN="$HF_TOKEN" --tag csm-runpod:latest .
```

### 3. Test locally (optional)

```bash
# Test the built image
docker run --rm -e HF_TOKEN="$HF_TOKEN" csm-runpod:latest

# Or test with the Python script
python test_local.py
```

## 🚀 RunPod Deployment

### 1. Push to Docker Registry

```bash
# Tag for your registry
docker tag csm-runpod:latest your-registry/csm-runpod:latest

# Push to registry
docker push your-registry/csm-runpod:latest
```

### 2. Deploy on RunPod

1. **Create a new serverless endpoint**
2. **Set the Docker image** to your pushed image
3. **Set environment variables:**
   - `HF_TOKEN`: Your Hugging Face token
   - `MODEL_NAME`: `sesame/csm-1b` (optional, this is the default)
   - `SAMPLING_RATE`: `24000` (optional, this is the default)

### 3. Test the endpoint

```bash
curl -X POST https://your-endpoint-url/run \
  -H "Content-Type: application/json" \
  -d '{
    "input": {
      "text": "Hello, this is a test of the CSM model.",
      "speaker": "0"
    }
  }'
```

## 📊 Expected Performance

With the model pre-cached in the image:
- **Cold start time**: ~10-30 seconds (model loading only)
- **Warm requests**: ~1-5 seconds (just inference)
- **Model size**: ~1-2GB (cached in image)

## 🔍 Troubleshooting

### Build Issues

1. **"No HF_TOKEN provided at build-time"**
   - Make sure `HF_TOKEN` is set: `echo $HF_TOKEN`
   - Use the build script: `./build.sh`

2. **Authentication errors during build**
   - Verify your HF_TOKEN is valid
   - Check if you have access to the `sesame/csm-1b` model

3. **Model download fails during build**
   - The build will continue (model downloads at runtime)
   - Check your internet connection
   - Verify model name is correct

### Runtime Issues

1. **"Authentication error"**
   - Ensure `HF_TOKEN` is set in RunPod environment
   - Check token permissions

2. **"Model not found"**
   - Verify `MODEL_NAME` environment variable
   - Check if model exists on Hugging Face

3. **Long cold starts**
   - This means the model wasn't cached during build
   - Rebuild with proper `HF_TOKEN`

## 🎯 Key Benefits

- **Fast cold starts**: Model is pre-cached in the Docker image
- **Cost effective**: No extended download times during runtime
- **Reliable**: No network dependencies during inference
- **Scalable**: Multiple containers can start quickly

## 📝 API Usage

### Request Format
```json
{
  "input": {
    "text": "Your text to synthesize",
    "speaker": "0"  // Optional speaker ID
  }
}
```

### Response Format
```json
{
  "sampling_rate": 24000,
  "audio_base64": "base64_encoded_wav_audio"
}
```

### Decode Audio
```python
import base64

# Decode the base64 audio
audio_bytes = base64.b64decode(response["audio_base64"])

# Save to file
with open("output.wav", "wb") as f:
    f.write(audio_bytes)
```

## 🔄 Updates

To update the model or code:
1. Make your changes
2. Rebuild with: `./build.sh`
3. Push new image to registry
4. Update RunPod endpoint to use new image
