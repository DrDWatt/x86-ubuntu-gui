#!/bin/bash

# x86 Ubuntu GUI Desktop Startup Script

set -e

echo "🚀 Starting x86 Ubuntu GUI Desktop Environment..."
echo "=================================================="

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Error: Docker is not running. Please start Docker first."
    exit 1
fi

# Check if docker-compose is available
if ! command -v docker-compose > /dev/null 2>&1; then
    echo "❌ Error: docker-compose is not installed or not in PATH."
    exit 1
fi

# Build and start the container
echo "🔨 Building and starting the container..."
docker-compose up -d --build

# Wait a moment for the service to start
echo "⏳ Waiting for services to start..."
sleep 10

# Check if the container is running
if docker-compose ps | grep -q "Up"; then
    echo "✅ Container is running successfully!"
    echo ""
    echo "🌐 Access Options:"
    echo "  • Web Browser: http://localhost:6080"
    echo "  • VNC Client:  localhost:5901 (password: vncpass)"
    echo ""
    echo "📁 Persistent Volumes:"
    echo "  • Workspace:  /workspace"
    echo "  • Downloads:  /home/ubuntu/Downloads"
    echo "  • Documents:  /home/ubuntu/Documents"
    echo "  • Desktop:    /home/ubuntu/Desktop"
    echo ""
    echo "🛠️  Pre-installed Applications:"
    echo "  • Firefox & Chromium browsers"
    echo "  • XFCE4 Terminal"
    echo "  • Thunar File Manager"
    echo "  • Text editors (Gedit, Vim, Nano)"
    echo "  • Development tools (Git, Python3)"
    echo ""
    echo "🔧 Management Commands:"
    echo "  • Stop:    docker-compose down"
    echo "  • Restart: docker-compose restart"
    echo "  • Logs:    docker-compose logs -f"
    echo ""
    
    # Try to open the web interface automatically
    if command -v open > /dev/null 2>&1; then
        echo "🌍 Opening web interface..."
        sleep 3
        open http://localhost:6080
    elif command -v xdg-open > /dev/null 2>&1; then
        echo "🌍 Opening web interface..."
        sleep 3
        xdg-open http://localhost:6080
    else
        echo "💡 Tip: Open http://localhost:6080 in your browser to access the desktop"
    fi
    
else
    echo "❌ Error: Container failed to start properly."
    echo "📋 Checking logs..."
    docker-compose logs
    exit 1
fi
