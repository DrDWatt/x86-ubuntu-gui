#!/bin/bash

# Rebuild x86 Ubuntu GUI container with Docker and editor improvements

set -e

echo "🔄 Rebuilding x86 Ubuntu GUI container with improvements..."
echo "============================================================"

# Stop existing container
echo "🛑 Stopping existing container..."
docker-compose down

# Remove existing image to force rebuild
echo "🗑️  Removing existing image..."
docker rmi x86-ubuntu-gui-x86-desktop 2>/dev/null || echo "Image not found, continuing..."

# Build new image with improvements
echo "🔨 Building new image with Docker and editor tools..."
docker-compose build --no-cache

# Start the improved container
echo "🚀 Starting improved container..."
docker-compose up -d

# Wait for services to start
echo "⏳ Waiting for services to initialize..."
sleep 15

# Test the improvements
echo "🧪 Testing improvements..."
echo ""

# Test VNC connection
echo "Testing VNC web interface..."
if curl -s http://localhost:6080 > /dev/null; then
    echo "✅ VNC web interface is accessible at http://localhost:6080"
else
    echo "❌ VNC web interface is not accessible"
fi

# Test Docker installation
echo ""
echo "Testing Docker installation..."
if docker exec x86-desktop docker --version > /dev/null 2>&1; then
    echo "✅ Docker CLI is installed and working"
    docker exec x86-desktop docker --version
else
    echo "❌ Docker CLI is not working"
fi

# Test Docker permissions
echo ""
echo "Testing Docker permissions..."
if docker exec x86-desktop docker info > /dev/null 2>&1; then
    echo "✅ Docker permissions are working"
else
    echo "❌ Docker permissions need fixing"
fi

# Test VS Code installation
echo ""
echo "Testing VS Code installation..."
if docker exec x86-desktop which code > /dev/null 2>&1; then
    echo "✅ VS Code is installed"
else
    echo "❌ VS Code is not installed"
fi

echo ""
echo "🎉 Container rebuild complete!"
echo ""
echo "📋 What's New:"
echo "  • ✅ Docker CLI pre-installed"
echo "  • ✅ Sudo package included"
echo "  • ✅ Visual Studio Code installed"
echo "  • ✅ Enhanced VNC startup script"
echo "  • ✅ Docker permissions auto-fixed on startup"
echo "  • ✅ Desktop shortcuts for all tools"
echo "  • ✅ Docker status check script on desktop"
echo ""
echo "🌐 Access your desktop at: http://localhost:6080"
echo "🐳 Docker should now work without permission issues"
echo ""
echo "If you encounter any issues, check the Docker status using the"
echo "docker-check.sh script on the desktop inside the container."
