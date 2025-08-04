#!/bin/bash

# Fix browser issues in the x86 Ubuntu GUI container

echo "🌐 Fixing browser issues..."
echo "=========================="

# Install Firefox from Mozilla PPA (not snap)
echo "📦 Installing Firefox from Mozilla PPA..."
docker exec --user root x86-desktop bash -c "
# Remove snap firefox if it exists
snap remove firefox 2>/dev/null || true

# Add Mozilla PPA for proper Firefox
add-apt-repository -y ppa:mozillateam/ppa
echo 'Package: *
Pin: release o=LP-PPA-mozillateam
Pin-Priority: 1001' > /etc/apt/preferences.d/mozilla-firefox

# Update and install Firefox
apt-get update
apt-get install -y firefox

# Install additional browser dependencies
apt-get install -y \
    libgtk-3-0 \
    libdbus-glib-1-2 \
    libxt6 \
    libxss1 \
    libgconf-2-4 \
    libasound2 \
    libxtst6 \
    libxrandr2 \
    libasound2-dev \
    libpangocairo-1.0-0 \
    libatk1.0-0 \
    libcairo-gobject2 \
    libgtk-3-0 \
    libgdk-pixbuf2.0-0

apt-get clean
rm -rf /var/lib/apt/lists/*
echo '✅ Firefox installed successfully'
"

# Fix Chromium browser
echo "🔧 Fixing Chromium browser..."
docker exec --user root x86-desktop bash -c "
# Install additional Chromium dependencies
apt-get update
apt-get install -y \
    chromium-browser \
    chromium-browser-l10n \
    chromium-codecs-ffmpeg

apt-get clean
rm -rf /var/lib/apt/lists/*
echo '✅ Chromium dependencies installed'
"

# Create browser launcher scripts with proper flags
echo "📝 Creating browser launcher scripts..."
docker exec x86-desktop bash -c "
# Firefox launcher
cat > /home/ubuntu/Desktop/launch-firefox.sh << 'EOF'
#!/bin/bash
export DISPLAY=:1
firefox --no-sandbox --disable-dev-shm-usage --disable-gpu --disable-software-rasterizer \$@
EOF
chmod +x /home/ubuntu/Desktop/launch-firefox.sh

# Chromium launcher
cat > /home/ubuntu/Desktop/launch-chromium.sh << 'EOF'
#!/bin/bash
export DISPLAY=:1
chromium-browser --no-sandbox --disable-dev-shm-usage --disable-gpu --disable-software-rasterizer --disable-extensions \$@
EOF
chmod +x /home/ubuntu/Desktop/launch-chromium.sh

echo '✅ Browser launcher scripts created'
"

# Update desktop shortcuts to use the launcher scripts
echo "🖥️  Updating desktop shortcuts..."
docker exec x86-desktop bash -c "
# Update Firefox desktop shortcut
cat > /home/ubuntu/Desktop/firefox.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Firefox
Comment=Web Browser
Exec=/home/ubuntu/Desktop/launch-firefox.sh
Icon=firefox
Path=
Terminal=false
StartupNotify=false
EOF
chmod +x /home/ubuntu/Desktop/firefox.desktop

# Create Chromium desktop shortcut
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

echo '✅ Desktop shortcuts updated'
"

# Test the browsers
echo "🧪 Testing browsers..."
echo ""

# Test Firefox
echo "Testing Firefox..."
docker exec x86-desktop bash -c "timeout 10 /home/ubuntu/Desktop/launch-firefox.sh --version 2>/dev/null" && echo "✅ Firefox is working" || echo "❌ Firefox needs more fixes"

# Test Chromium
echo "Testing Chromium..."
docker exec x86-desktop bash -c "timeout 10 /home/ubuntu/Desktop/launch-chromium.sh --version 2>/dev/null" && echo "✅ Chromium is working" || echo "❌ Chromium needs more fixes"

echo ""
echo "🎉 Browser fix complete!"
echo ""
echo "📋 What was fixed:"
echo "  • ✅ Firefox installed from Mozilla PPA (not snap)"
echo "  • ✅ Chromium dependencies updated"
echo "  • ✅ Browser launcher scripts created with proper flags"
echo "  • ✅ Desktop shortcuts updated"
echo ""
echo "🌐 You can now launch browsers from:"
echo "  • Desktop shortcuts (Firefox, Chromium)"
echo "  • Terminal: /home/ubuntu/Desktop/launch-firefox.sh"
echo "  • Terminal: /home/ubuntu/Desktop/launch-chromium.sh"
