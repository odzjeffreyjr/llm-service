#!/bin/bash

# Add libmtmd.so location to library path
export LD_LIBRARY_PATH=/app/server/llama.cpp/build/bin:$LD_LIBRARY_PATH

# Start llama-server in the background
/app/server/llama.cpp/build/bin/llama-server \
    --model /app/server/models/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf \
    --host 0.0.0.0 \
    --port 8081 &

# Wait briefly to make sure llama-server starts up
sleep 2

# Start Node.js server
npm start
