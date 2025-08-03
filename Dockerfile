# Use Ubuntu as base image for better compatibility with llama.cpp
FROM ubuntu:22.04

# Install dependencies including clang and Python
RUN apt-get update && apt-get install -y \
    curl \
    git \
    build-essential \
    cmake \
    nodejs \
    npm \
    python3 \
    python3-pip \
    clang \
    libcurl4-openssl-dev \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Clone and build llama.cpp
RUN git clone https://github.com/ggerganov/llama.cpp.git /tmp/llama.cpp && \
    cd /tmp/llama.cpp && \
    mkdir build && cd build && \
    cmake .. && \
    make && \
    mkdir -p /app/server/llama.cpp && \
    cp -r /tmp/llama.cpp/* /app/server/llama.cpp/ && \
    rm -rf /tmp/llama.cpp

# Copy package.json first for better Docker layer caching
COPY server/package*.json ./server/
WORKDIR /app/server
RUN npm ci --only=production

# Copy server code
COPY server/ ./

# Copy environment file
COPY server/.env ./server/.env

# Copy model directory (make sure to add your model file here)
COPY model/ ./models/

# Make start script executable
COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh

# Create non-root user for security
RUN useradd -m -u 1000 appuser && \
    chown -R appuser:appuser /app
USER appuser


# Cloud Run default port
ENV PORT=8080
# Expose port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Start the application
CMD ["/app/start.sh"]