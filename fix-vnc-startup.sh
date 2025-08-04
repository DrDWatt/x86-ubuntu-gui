#!/bin/bash

# Fix VNC startup script for x86-ubuntu-gui container
echo "Fixing VNC startup script..."

# Update the xstartup script with proper XFCE4 configuration
docker exec x86-desktop bash -c 'cat > /home/ubuntu/.vnc/xstartup << "EOF"
#!/bin/bash
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
export XKL_XMODMAP_DISABLE=1
export XDG_CURRENT_DESKTOP=XFCE
export XDG_SESSION_DESKTOP=xfce
export DESKTOP_SESSION=xfce
exec startxfce4
EOF'

# Make it executable
docker exec x86-desktop chmod +x /home/ubuntu/.vnc/xstartup

# Restart VNC server
echo "Restarting VNC server..."
docker exec x86-desktop bash -c "export USER=ubuntu HOME=/home/ubuntu DISPLAY=:1 RESOLUTION=1920x1080 VNC_COL_DEPTH=24 && cd /home/ubuntu && vncserver -kill :1 || true"
docker exec x86-desktop bash -c "export USER=ubuntu HOME=/home/ubuntu DISPLAY=:1 RESOLUTION=1920x1080 VNC_COL_DEPTH=24 && cd /home/ubuntu && vncserver :1 -geometry \$RESOLUTION -depth \$VNC_COL_DEPTH -localhost no"

echo "VNC server should now be accessible at:"
echo "  - Web browser: http://localhost:6080"
echo "  - VNC client: localhost:5901"
echo ""
echo "Testing connections..."
curl -I http://localhost:6080 > /dev/null 2>&1 && echo "✅ Web interface (port 6080) is accessible" || echo "❌ Web interface (port 6080) is not accessible"
nc -z localhost 5901 > /dev/null 2>&1 && echo "✅ VNC port (5901) is accessible" || echo "❌ VNC port (5901) is not accessible"
