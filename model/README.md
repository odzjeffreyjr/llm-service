# Model Directory

This directory should contain your GGUF model file.

## Required Model

Download the TinyLlama GGUF model:

**Model Repository:** `TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF`
**Recommended File:** `tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf`
**Size:** ~637MB

## Download Instructions

### Method 1: HuggingFace Hub (Recommended) 🚀

This is the fastest and most reliable method:

```bash
# Install huggingface-hub
pip3 install huggingface-hub

# Download the specific model file
huggingface-cli download TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf --local-dir . --local-dir-use-symlinks False
```

### Method 2: HuggingFace Web Interface

1. Go to: https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF
2. Under "Download Model", enter the model repo: `TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF`
3. Below it, enter the specific filename: `tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf`
4. Click Download

### Method 3: Direct Download with curl (Linux/macOS/WSL)
```bash
curl -L -o tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/resolve/main/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf
```

### Method 4: PowerShell (Windows)
```powershell
Invoke-WebRequest -Uri "https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/resolve/main/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf" -OutFile "tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf"
```

### Method 5: wget
```bash
wget -O tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/resolve/main/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf
```

## Alternative Models

You can also use other GGUF models. Just make sure to:
1. Update the filename in `server/index.js` 
2. Adjust memory and CPU resources in deployment scripts if needed

Popular alternatives:
- `llama-2-7b-chat.q4_0.gguf` (larger, better quality)
- `mistral-7b-instruct-v0.1.q4_0.gguf` (Mistral model)
- `codellama-7b-instruct.q4_0.gguf` (Code-focused)

**Note:** This file will be ignored by git due to its large size.
