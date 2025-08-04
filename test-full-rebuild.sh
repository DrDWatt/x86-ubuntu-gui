#!/bin/bash

# Test full rebuild to ensure all tools work on container restart/rebuild

echo "🔄 Testing Full Container Rebuild..."
echo "===================================="

# Stop and remove everything
echo "🛑 Stopping and removing existing container..."
docker-compose down
docker rmi x86-ubuntu-gui-x86-desktop 2>/dev/null || echo "Image not found, continuing..."

# Build fresh container
echo "🔨 Building fresh container from scratch..."
docker-compose build --no-cache

# Start the container
echo "🚀 Starting fresh container..."
docker-compose up -d

# Wait for services to initialize
echo "⏳ Waiting for services to initialize (30 seconds)..."
sleep 30

# Test all components
echo "🧪 Testing All Components..."
echo "============================="

# Test VNC
echo "1. Testing VNC Web Interface..."
if curl -s http://localhost:6080 > /dev/null; then
    echo "   ✅ VNC web interface is accessible"
else
    echo "   ❌ VNC web interface failed"
fi

# Test Docker
echo ""
echo "2. Testing Docker Installation..."
if docker exec x86-desktop docker --version > /dev/null 2>&1; then
    echo "   ✅ Docker CLI is working"
    docker exec x86-desktop docker --version | sed 's/^/   /'
else
    echo "   ❌ Docker CLI failed"
fi

# Test Docker permissions
echo ""
echo "3. Testing Docker Permissions..."
if docker exec x86-desktop docker info > /dev/null 2>&1; then
    echo "   ✅ Docker permissions are working"
else
    echo "   ❌ Docker permissions failed"
fi

# Test Firefox ESR
echo ""
echo "4. Testing Firefox ESR..."
if docker exec x86-desktop firefox-esr --version > /dev/null 2>&1; then
    echo "   ✅ Firefox ESR is working"
    docker exec x86-desktop firefox-esr --version | sed 's/^/   /'
else
    echo "   ❌ Firefox ESR failed"
fi

# Test Google Chrome
echo ""
echo "5. Testing Google Chrome..."
if docker exec x86-desktop google-chrome-stable --version > /dev/null 2>&1; then
    echo "   ✅ Google Chrome is working"
    docker exec x86-desktop google-chrome-stable --version | sed 's/^/   /'
else
    echo "   ❌ Google Chrome failed"
fi

# Test Sudo
echo ""
echo "6. Testing Sudo..."
if docker exec x86-desktop which sudo > /dev/null 2>&1; then
    echo "   ✅ Sudo is installed"
else
    echo "   ❌ Sudo is missing"
fi

# Test Editors
echo ""
echo "7. Testing Editors..."
editors=("vim" "nano" "emacs" "gedit")
for editor in "${editors[@]}"; do
    if docker exec x86-desktop which $editor > /dev/null 2>&1; then
        echo "   ✅ $editor is available"
    else
        echo "   ❌ $editor is missing"
    fi
done

# Test Desktop Shortcuts
echo ""
echo "8. Testing Desktop Shortcuts..."
shortcuts=("firefox.desktop" "chrome.desktop" "terminal.desktop" "filemanager.desktop" "emacs.desktop")
for shortcut in "${shortcuts[@]}"; do
    if docker exec x86-desktop test -f "/home/ubuntu/Desktop/$shortcut"; then
        echo "   ✅ $shortcut exists"
    else
        echo "   ❌ $shortcut is missing"
    fi
done

# Test Launcher Scripts
echo ""
echo "9. Testing Launcher Scripts..."
launchers=("launch-firefox.sh" "launch-chrome.sh")
for launcher in "${launchers[@]}"; do
    if docker exec x86-desktop test -x "/home/ubuntu/Desktop/$launcher"; then
        echo "   ✅ $launcher is executable"
    else
        echo "   ❌ $launcher is missing or not executable"
    fi
done

# Test Docker Test
echo ""
echo "10. Testing Docker Functionality..."
if docker exec x86-desktop docker run --rm hello-world > /dev/null 2>&1; then
    echo "    ✅ Docker can run containers"
else
    echo "    ❌ Docker cannot run containers"
fi

echo ""
echo "🎯 Test Summary:"
echo "================"

# Count successes
total_tests=10
passed_tests=0

# Re-run quick tests for summary
curl -s http://localhost:6080 > /dev/null && ((passed_tests++))
docker exec x86-desktop docker --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop docker info > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop firefox-esr --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop google-chrome-stable --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop which sudo > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop which vim > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop test -f "/home/ubuntu/Desktop/firefox.desktop" && ((passed_tests++))
docker exec x86-desktop test -x "/home/ubuntu/Desktop/launch-firefox.sh" && ((passed_tests++))
docker exec x86-desktop docker run --rm hello-world > /dev/null 2>&1 && ((passed_tests++))

echo "Passed: $passed_tests/$total_tests tests"

if [ $passed_tests -eq $total_tests ]; then
    echo "🎉 ALL TESTS PASSED! Container is fully functional after rebuild."
else
    echo "⚠️  Some tests failed. Check the output above for details."
fi

echo ""
echo "🌐 Access your desktop at: http://localhost:6080"
echo "🐳 Docker commands should work in the container terminal"
echo "🌍 Browsers should work from desktop shortcuts"
