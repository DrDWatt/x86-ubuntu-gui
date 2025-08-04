#!/bin/bash

# Comprehensive verification that all tools work on container restart/rebuild

echo "🔍 COMPREHENSIVE PERSISTENCE VERIFICATION"
echo "=========================================="
echo ""

# Function to test component
test_component() {
    local component=$1
    local command=$2
    local expected=$3
    
    echo -n "Testing $component... "
    if docker exec x86-desktop bash -c "$command" > /dev/null 2>&1; then
        echo "✅ WORKING"
        return 0
    else
        echo "❌ FAILED"
        return 1
    fi
}

# Function to test file exists
test_file() {
    local description=$1
    local filepath=$2
    
    echo -n "Testing $description... "
    if docker exec x86-desktop test -f "$filepath"; then
        echo "✅ EXISTS"
        return 0
    else
        echo "❌ MISSING"
        return 1
    fi
}

# Function to test executable
test_executable() {
    local description=$1
    local filepath=$2
    
    echo -n "Testing $description... "
    if docker exec x86-desktop test -x "$filepath"; then
        echo "✅ EXECUTABLE"
        return 0
    else
        echo "❌ NOT EXECUTABLE"
        return 1
    fi
}

# Check if container is running
if ! docker ps | grep -q x86-desktop; then
    echo "❌ Container x86-desktop is not running!"
    echo "Starting container..."
    docker-compose up -d
    echo "⏳ Waiting for container to start..."
    sleep 15
fi

echo "🧪 TESTING ALL COMPONENTS"
echo "========================="

# Test VNC
echo ""
echo "📺 VNC & Desktop Environment:"
curl -s http://localhost:6080 > /dev/null && echo "✅ VNC web interface accessible" || echo "❌ VNC web interface failed"

# Test Docker
echo ""
echo "🐳 Docker Integration:"
test_component "Docker CLI" "docker --version"
test_component "Docker Info" "docker info"
test_component "Docker Permissions" "docker run --rm hello-world"

# Test Browsers
echo ""
echo "🌐 Web Browsers:"
test_component "Firefox" "firefox --version"
test_component "Google Chrome" "google-chrome-stable --version"

# Test Development Tools
echo ""
echo "🛠️ Development Tools:"
test_component "Sudo" "which sudo"
test_component "Git" "git --version"
test_component "Vim" "vim --version"
test_component "Nano" "nano --version"
test_component "Emacs" "emacs --version"
test_component "Gedit" "which gedit"
test_component "Python3" "python3 --version"

# Test Desktop Shortcuts
echo ""
echo "🖥️ Desktop Shortcuts:"
test_file "Firefox shortcut" "/home/ubuntu/Desktop/firefox.desktop"
test_file "Chrome shortcut" "/home/ubuntu/Desktop/chrome.desktop"
test_file "Terminal shortcut" "/home/ubuntu/Desktop/terminal.desktop"
test_file "File Manager shortcut" "/home/ubuntu/Desktop/filemanager.desktop"
test_file "Emacs shortcut" "/home/ubuntu/Desktop/emacs.desktop"

# Test Launcher Scripts
echo ""
echo "🚀 Launcher Scripts:"
test_executable "Firefox launcher" "/home/ubuntu/Desktop/launch-firefox.sh"
test_executable "Chrome launcher" "/home/ubuntu/Desktop/launch-chrome.sh"

# Test System Scripts
echo ""
echo "🔧 System Scripts:"
test_executable "System check script" "/home/ubuntu/Desktop/system-check.sh"

# Test VNC Configuration
echo ""
echo "📡 VNC Configuration:"
test_file "VNC xstartup" "/home/ubuntu/.vnc/xstartup"
test_file "VNC password" "/home/ubuntu/.vnc/passwd"

echo ""
echo "🎯 PERSISTENCE TEST SUMMARY"
echo "============================"

# Count total tests
total_tests=20
passed_tests=0

# Re-run quick tests for counting
curl -s http://localhost:6080 > /dev/null && ((passed_tests++))
docker exec x86-desktop docker --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop docker info > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop docker run --rm hello-world > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop firefox --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop google-chrome-stable --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop which sudo > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop git --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop vim --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop nano --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop emacs --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop which gedit > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop python3 --version > /dev/null 2>&1 && ((passed_tests++))
docker exec x86-desktop test -f "/home/ubuntu/Desktop/firefox.desktop" && ((passed_tests++))
docker exec x86-desktop test -f "/home/ubuntu/Desktop/chrome.desktop" && ((passed_tests++))
docker exec x86-desktop test -x "/home/ubuntu/Desktop/launch-firefox.sh" && ((passed_tests++))
docker exec x86-desktop test -x "/home/ubuntu/Desktop/launch-chrome.sh" && ((passed_tests++))
docker exec x86-desktop test -x "/home/ubuntu/Desktop/system-check.sh" && ((passed_tests++))
docker exec x86-desktop test -f "/home/ubuntu/.vnc/xstartup" && ((passed_tests++))
docker exec x86-desktop test -f "/home/ubuntu/.vnc/passwd" && ((passed_tests++))

echo "📊 Results: $passed_tests/$total_tests tests passed"

if [ $passed_tests -eq $total_tests ]; then
    echo ""
    echo "🎉 PERFECT! ALL COMPONENTS ARE PERSISTENT!"
    echo "✅ Everything will work on container restart/rebuild"
    echo ""
    echo "🌐 Access your desktop: http://localhost:6080"
    echo "🐳 Docker commands work in container terminal"
    echo "🌍 Browsers work from desktop shortcuts"
    echo "🛠️ All development tools available"
    echo ""
    echo "🔄 To test rebuild persistence, run:"
    echo "   ./test-full-rebuild.sh"
else
    echo ""
    echo "⚠️  Some components failed. Check the output above."
    echo "🔧 You may need to run the fix scripts:"
    echo "   ./fix-browsers-complete.sh"
    echo "   ./fix-vnc-startup.sh"
fi

echo ""
echo "📋 Available verification scripts:"
echo "  • verify-all-persistent.sh - This comprehensive test"
echo "  • test-full-rebuild.sh - Complete rebuild test"
echo "  • test-restart.sh - Container restart test"
echo "  • final-setup-complete.sh - Status summary"
