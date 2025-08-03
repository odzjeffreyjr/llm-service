#!/bin/bash

# Test script for the LLM service
# Usage: ./test-service.sh [BASE_URL] [API_KEY]

BASE_URL=${1:-"http://localhost:8080"}
API_KEY=${2:-""}

echo "Testing LLM Service at $BASE_URL"

# Common header with optional API key
API_HEADER=""
if [[ -n "$API_KEY" ]]; then
  API_HEADER="-H \"x-api-key: $API_KEY\""
fi

# Test health endpoint
echo "1. Testing health endpoint..."
curl -f "$BASE_URL/health" || echo "Health check failed"
echo ""

# Test chat endpoint
echo "2. Testing chat endpoint..."
eval curl -X POST "$BASE_URL/api/chat" \
  -H "Content-Type: application/json" \
  $API_HEADER \
  -d '{"message": "Tell me about Jeffrey Oduman"}' \
  | python3 -m json.tool || echo "Chat test failed"
echo ""

# Test with different question
echo "3. Testing with technical question..."
eval curl -X POST "$BASE_URL/api/chat" \
  -H "Content-Type: application/json" \
  $API_HEADER \
  -d '{"message": "What technologies does Jeffrey work with?"}' \
  | python3 -m json.tool || echo "Technical question test failed"
echo ""

# Test error handling
echo "4. Testing error handling..."
eval curl -X POST "$BASE_URL/api/chat" \
  -H "Content-Type: application/json" \
  $API_HEADER \
  -d '{"invalid": "json"}' \
  | python3 -m json.tool || echo "Error handling test failed"
echo ""

echo "Testing completed!"
