#!/bin/bash

# Install VS Code inside the running container

echo "📦 Installing Visual Studio Code..."
echo "=================================="

# Install VS Code using the official method
docker exec --user root x86-desktop bash -c "
# Download and install VS Code
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
install -o root -g root -m 644 packages.microsoft.gpg /etc/apt/trusted.gpg.d/
echo 'deb [arch=amd64,arm64,armhf signed-by=/etc/apt/trusted.gpg.d/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main' > /etc/apt/sources.list.d/vscode.list
apt-get update
apt-get install -y code
apt-get clean
rm -rf /var/lib/apt/lists/*
echo '✅ VS Code installed successfully'
"

# Create VS Code desktop shortcut
docker exec x86-desktop bash -c "
cat > /home/ubuntu/Desktop/vscode.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Visual Studio Code
Comment=Code Editor
Exec=code --no-sandbox --user-data-dir=/home/ubuntu/.vscode
Icon=code
Path=
Terminal=false
StartupNotify=false
EOF
chmod +x /home/ubuntu/Desktop/vscode.desktop
echo '✅ VS Code desktop shortcut created'
"

echo ""
echo "🎉 VS Code installation complete!"
echo "You can now launch VS Code from the desktop or terminal inside the container."
