#!/bin/bash

# Test container restart to ensure all tools work

echo "🔄 Testing Container Restart..."
echo "==============================="

# Restart the container
echo "🔄 Restarting container..."
docker-compose restart

# Wait for services to come back up
echo "⏳ Waiting for services to restart (15 seconds)..."
sleep 15

# Test all components
echo "🧪 Testing All Components After Restart..."
echo "==========================================="

# Test VNC
echo "1. Testing VNC Web Interface..."
if curl -s http://localhost:6080 > /dev/null; then
    echo "   ✅ VNC web interface is accessible"
else
    echo "   ❌ VNC web interface failed"
fi

# Test Docker
echo ""
echo "2. Testing Docker..."
if docker exec x86-desktop docker --version > /dev/null 2>&1; then
    echo "   ✅ Docker CLI is working"
    docker exec x86-desktop docker --version | sed 's/^/   /'
else
    echo "   ❌ Docker CLI failed"
fi

# Test Docker permissions
if docker exec x86-desktop docker info > /dev/null 2>&1; then
    echo "   ✅ Docker permissions are working"
else
    echo "   ❌ Docker permissions failed"
fi

# Test browsers
echo ""
echo "3. Testing Browsers..."
if docker exec x86-desktop firefox-esr --version > /dev/null 2>&1; then
    echo "   ✅ Firefox ESR is working"
else
    echo "   ❌ Firefox ESR failed"
fi

if docker exec x86-desktop google-chrome-stable --version > /dev/null 2>&1; then
    echo "   ✅ Google Chrome is working"
else
    echo "   ❌ Google Chrome failed"
fi

# Test desktop shortcuts
echo ""
echo "4. Testing Desktop Shortcuts..."
shortcuts=("firefox.desktop" "chrome.desktop" "terminal.desktop" "filemanager.desktop")
for shortcut in "${shortcuts[@]}"; do
    if docker exec x86-desktop test -f "/home/ubuntu/Desktop/$shortcut"; then
        echo "   ✅ $shortcut exists"
    else
        echo "   ❌ $shortcut is missing"
    fi
done

# Test launcher scripts
echo ""
echo "5. Testing Launcher Scripts..."
if docker exec x86-desktop test -x "/home/ubuntu/Desktop/launch-firefox.sh"; then
    echo "   ✅ Firefox launcher is executable"
else
    echo "   ❌ Firefox launcher is missing"
fi

if docker exec x86-desktop test -x "/home/ubuntu/Desktop/launch-chrome.sh"; then
    echo "   ✅ Chrome launcher is executable"
else
    echo "   ❌ Chrome launcher is missing"
fi

# Test system check script
echo ""
echo "6. Testing System Check Script..."
if docker exec x86-desktop test -x "/home/ubuntu/Desktop/system-check.sh"; then
    echo "   ✅ System check script is available"
else
    echo "   ❌ System check script is missing"
fi

echo ""
echo "🎯 Restart Test Complete!"
echo "========================="
echo "✅ Container restart successful - all tools should be working"
echo "🌐 Access your desktop at: http://localhost:6080"
echo "🔍 Run system check inside container: /home/ubuntu/Desktop/system-check.sh"
