# PowerShell Test script for the LLM service
# Usage: .\test-service.ps1 -BaseUrl "http://localhost:8080" -ApiKey "your-default-api-key-here"

param(
    [Parameter(Mandatory=$false)]
    [string]$BaseUrl = "http://localhost:8080",

    [Parameter(Mandatory=$false)]
    [string]$ApiKey = "your-default-api-key-here"
)


Write-Host "Testing LLM Service at $BaseUrl" -ForegroundColor Green

# Test health endpoint
Write-Host "1. Testing health endpoint..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$BaseUrl/health" -UseBasicParsing
    if ($response.StatusCode -eq 200) {
        Write-Host "Health check passed!" -ForegroundColor Green
        $response.Content | ConvertFrom-Json | ConvertTo-Json -Depth 3
    }
} catch {
    Write-Host "Health check failed: $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ""

# Test chat endpoint
Write-Host "2. Testing chat endpoint..." -ForegroundColor Yellow
try {
    $body = @{
        message = "Tell me about Jeffrey Oduman"
    } | ConvertTo-Json

    $response = Invoke-WebRequest -Uri "$BaseUrl/api/chat" -Method POST -Body $body -ContentType "application/json" -Headers @{ "x-api-key" = $ApiKey } -UseBasicParsing
    if ($response.StatusCode -eq 200) {
        Write-Host "Chat endpoint working!" -ForegroundColor Green
        $response.Content | ConvertFrom-Json | ConvertTo-Json -Depth 3
    }
} catch {
    Write-Host "Chat test failed: $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ""

# Test with technical question
Write-Host "3. Testing with technical question..." -ForegroundColor Yellow
try {
    $body = @{
        message = "What technologies does Jeffrey work with?"
    } | ConvertTo-Json

    $response = Invoke-WebRequest -Uri "$BaseUrl/api/chat" -Method POST -Body $body -ContentType "application/json" -Headers @{ "x-api-key" = $ApiKey } -UseBasicParsing
    if ($response.StatusCode -eq 200) {
        Write-Host "Technical question test passed!" -ForegroundColor Green
        $response.Content | ConvertFrom-Json | ConvertTo-Json -Depth 3
    }
} catch {
    Write-Host "Technical question test failed: $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ""

# Test error handling
Write-Host "4. Testing error handling..." -ForegroundColor Yellow
try {
    $body = @{
        invalid = "json"
    } | ConvertTo-Json

    $response = Invoke-WebRequest -Uri "$BaseUrl/api/chat" -Method POST -Body $body -ContentType "application/json" -Headers @{ "x-api-key" = $ApiKey } -UseBasicParsing
    Write-Host "Should have failed with 400 error" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode -eq 400) {
        Write-Host "Error handling working correctly!" -ForegroundColor Green
    } else {
        Write-Host "Unexpected error: $($_.Exception.Message)" -ForegroundColor Red
    }
}
Write-Host ""

Write-Host "Testing completed!" -ForegroundColor Green
