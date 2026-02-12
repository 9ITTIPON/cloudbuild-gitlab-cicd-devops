#!/bin/bash
# Step-by-step testing script for local development

set -e

echo "============================================"
echo "🧪 Local Testing Script"
echo "============================================"
echo ""

# Step 1: Test Python application
echo "Step 1️⃣: Testing Python application directly"
echo "-------------------------------------------"
python3 src/main.py demo
echo "✅ Python app works!"
echo ""

# Step 2: Run tests
echo "Step 2️⃣: Running unit tests"
echo "-------------------------------------------"
if command -v pytest &> /dev/null; then
    pytest tests/ -v
    echo "✅ Tests passed!"
else
    echo "⚠️  pytest not installed, skipping tests"
    echo "   Install with: pip3 install pytest"
fi
echo ""

# Step 3: Check if Docker is available
echo "Step 3️⃣: Checking Docker availability"
echo "-------------------------------------------"
if command -v docker &> /dev/null; then
    echo "✅ Docker is installed: $(docker --version)"
else
    echo "❌ Docker not found. Please install Docker Desktop"
    exit 1
fi
echo ""

# Step 4: Build Docker image
echo "Step 4️⃣: Building Docker image"
echo "-------------------------------------------"
docker build -t etl-demo:local .
echo "✅ Docker image built successfully!"
echo ""

# Step 5: Run Docker container
echo "Step 5️⃣: Running Docker container"
echo "-------------------------------------------"
docker run --rm etl-demo:local
echo "✅ Container ran successfully!"
echo ""

# Step 6: Check image size
echo "Step 6️⃣: Image information"
echo "-------------------------------------------"
docker images etl-demo:local --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"
echo ""

echo "============================================"
echo "✅ All local tests completed!"
echo "============================================"
echo ""
echo "Next steps:"
echo "  1. Push to GitLab: git push origin main"
echo "  2. Or test with Cloud Build: ./scripts/test-cloudbuild.sh"
