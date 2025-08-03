# LLM Service for Jeffrey Oduman's Portfolio

This service provides an LLM-powered chatbot that can answer questions about Jeffrey Oduman using a local TinyLlama model.

## Structure

```
llm-service/
├── model/                     # GGUF model files
│   └── tinyllama-q4_0.gguf   # Download this model
├── server/                    # Node.js Express API
│   ├── package.json
│   ├── index.js              # Main API server
│   ├── .env                  # Environment variables
│   └── llama.cpp/            # Built by Dockerfile
└── Dockerfile                # Cloud Run container
```

## Setup Instructions

### 1. Download the Model

Download the TinyLlama GGUF model and place it in the `model/` directory.

**Recommended method (fastest):**

```bash
# Install huggingface-hub
pip3 install huggingface-hub

# Download the model file
huggingface-cli download TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf --local-dir ./model --local-dir-use-symlinks False
```

**Alternative with curl:**
```bash
curl -L -o model/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/resolve/main/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf
```

### 2. Local Development

```bash
# Install dependencies
cd server
npm install

# Run locally (requires llama.cpp to be built)
npm start
```

### 3. Build and Test with Docker

```bash
# Navigate to the llm-service directory first
cd "llm-service"

# Build the Docker image
docker build -t llm-service .

# Run locally
docker run -p 8080:8080 llm-service

# Test the service
curl http://localhost:8080/health
curl -X POST http://localhost:8080/api/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "What is Jeffrey GPA?"}'
```

### 4. Deploy to Google Cloud Run

```bash
# Build and push to Google Container Registry
export PROJECT_ID=your-gcp-project-id
docker build -t gcr.io/$PROJECT_ID/llm-service .
docker push gcr.io/$PROJECT_ID/llm-service

# Deploy to Cloud Run
gcloud run deploy llm-service \
  --image gcr.io/$PROJECT_ID/llm-service \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --memory 5Gi \
  --cpu 2 \
  --timeout 300 \
  --max-instances 5
```

## API Endpoints

### Health Check
```
GET /health
```

### Chat API
```
POST /api/chat
Content-Type: application/json

{
  "message": "Your question here",
  "context": "Optional context"
}
```

## Environment Variables

- `PORT`: Server port (default: 8080)
- `NODE_ENV`: Environment (development/production)
- `ALLOWED_ORIGINS`: Comma-separated list of allowed CORS origins
- `MODEL_PATH`: Path to the GGUF model file

## Notes

- The model file is about 637MB and will increase the Docker image size
- Cloud Run timeout is set to 5 minutes to accommodate model loading
- Memory is set to 2GB to handle the model in memory
- Rate limiting is enabled (100 requests per 15 minutes per IP)

## Security Features

- CORS protection
- Helmet.js security headers
- Rate limiting
- Input validation
- Non-root user in Docker container
