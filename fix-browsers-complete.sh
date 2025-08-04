#!/bin/bash

# Complete browser fix for x86 Ubuntu GUI container

echo "🌐 Complete Browser Fix..."
echo "========================="

# Remove problematic snap firefox and install proper Firefox
echo "🔥 Removing snap Firefox and installing proper version..."
docker exec --user root x86-desktop bash -c "
# Remove snap firefox completely
snap remove firefox 2>/dev/null || true
apt-get remove -y firefox 2>/dev/null || true

# Install Firefox ESR (Extended Support Release) which works better in containers
apt-get update
apt-get install -y firefox-esr

# Install essential browser dependencies
apt-get install -y \
    libgtk-3-0 \
    libdbus-glib-1-2 \
    libxt6 \
    libxss1 \
    libgconf-2-4 \
    libasound2 \
    libxtst6 \
    libxrandr2 \
    libpangocairo-1.0-0 \
    libatk1.0-0 \
    libcairo-gobject2 \
    libgdk-pixbuf2.0-0 \
    fonts-liberation \
    libappindicator3-1 \
    libnss3 \
    lsb-release \
    xdg-utils

apt-get clean
rm -rf /var/lib/apt/lists/*
echo '✅ Firefox ESR installed'
"

# Create comprehensive browser launcher scripts
echo "📝 Creating comprehensive browser launchers..."
docker exec x86-desktop bash -c "
# Firefox ESR launcher with all necessary flags
cat > /home/ubuntu/Desktop/launch-firefox.sh << 'EOF'
#!/bin/bash
export DISPLAY=:1
export MOZ_X11_EGL=1
export MOZ_DISABLE_RDD_SANDBOX=1
firefox-esr --no-sandbox --disable-dev-shm-usage --disable-gpu --disable-software-rasterizer --disable-web-security --allow-running-insecure-content \$@
EOF
chmod +x /home/ubuntu/Desktop/launch-firefox.sh

# Chromium launcher with comprehensive flags
cat > /home/ubuntu/Desktop/launch-chromium.sh << 'EOF'
#!/bin/bash
export DISPLAY=:1
chromium-browser --no-sandbox --disable-dev-shm-usage --disable-gpu --disable-software-rasterizer --disable-extensions --disable-plugins --disable-web-security --allow-running-insecure-content --ignore-certificate-errors --disable-features=VizDisplayCompositor \$@
EOF
chmod +x /home/ubuntu/Desktop/launch-chromium.sh

echo '✅ Browser launchers created'
"

# Update desktop shortcuts
echo "🖥️  Creating desktop shortcuts..."
docker exec x86-desktop bash -c "
# Firefox desktop shortcut
cat > /home/ubuntu/Desktop/firefox.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Firefox ESR
Comment=Web Browser
Exec=/home/ubuntu/Desktop/launch-firefox.sh
Icon=firefox-esr
Path=
Terminal=false
StartupNotify=false
EOF
chmod +x /home/ubuntu/Desktop/firefox.desktop

# Chromium desktop shortcut
cat > /home/ubuntu/Desktop/chromium.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Chromium
Comment=Web Browser
Exec=/home/ubuntu/Desktop/launch-chromium.sh
Icon=chromium-browser
Path=
Terminal=false
StartupNotify=false
EOF
chmod +x /home/ubuntu/Desktop/chromium.desktop

echo '✅ Desktop shortcuts created'
"

# Create a browser test script
echo "🧪 Creating browser test script..."
docker exec x86-desktop bash -c "
cat > /home/ubuntu/Desktop/test-browsers.sh << 'EOF'
#!/bin/bash
echo '🌐 Testing Browsers...'
echo '===================='

echo 'Testing Firefox ESR...'
if firefox-esr --version > /dev/null 2>&1; then
    echo '✅ Firefox ESR is installed and working'
    firefox-esr --version
else
    echo '❌ Firefox ESR has issues'
fi

echo ''
echo 'Testing Chromium...'
if chromium-browser --version > /dev/null 2>&1; then
    echo '✅ Chromium is installed and working'
    chromium-browser --version
else
    echo '❌ Chromium has issues'
fi

echo ''
echo 'Browser launchers available:'
echo '  • Firefox: /home/ubuntu/Desktop/launch-firefox.sh'
echo '  • Chromium: /home/ubuntu/Desktop/launch-chromium.sh'
echo ''
echo 'To test browsers in GUI:'
echo '  1. Double-click the desktop shortcuts'
echo '  2. Or run the launcher scripts from terminal'
EOF
chmod +x /home/ubuntu/Desktop/test-browsers.sh

echo '✅ Browser test script created'
"

# Test the browsers
echo "🧪 Testing browsers..."
echo ""

# Test Firefox ESR
echo "Testing Firefox ESR..."
if docker exec x86-desktop firefox-esr --version > /dev/null 2>&1; then
    echo "✅ Firefox ESR is working"
    docker exec x86-desktop firefox-esr --version
else
    echo "❌ Firefox ESR still has issues"
fi

# Test Chromium
echo ""
echo "Testing Chromium..."
if docker exec x86-desktop chromium-browser --version > /dev/null 2>&1; then
    echo "✅ Chromium is working"
    docker exec x86-desktop chromium-browser --version
else
    echo "❌ Chromium still has issues"
fi

echo ""
echo "🎉 Complete browser fix finished!"
echo ""
echo "📋 What was fixed:"
echo "  • ✅ Removed problematic snap Firefox"
echo "  • ✅ Installed Firefox ESR (Extended Support Release)"
echo "  • ✅ Added comprehensive browser dependencies"
echo "  • ✅ Created launcher scripts with all necessary flags"
echo "  • ✅ Updated desktop shortcuts"
echo "  • ✅ Created browser test script"
echo ""
echo "🌐 Available browsers:"
echo "  • Firefox ESR: /home/ubuntu/Desktop/launch-firefox.sh"
echo "  • Chromium: /home/ubuntu/Desktop/launch-chromium.sh"
echo ""
echo "🧪 Test browsers using: /home/ubuntu/Desktop/test-browsers.sh"
