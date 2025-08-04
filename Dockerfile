# Use Ubuntu 22.04 LTS as base image for x86 emulation
FROM --platform=linux/amd64 ubuntu:22.04

# Set environment variables to avoid interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC
ENV USER=ubuntu
ENV PASSWORD=vncpass
ENV RESOLUTION=1920x1080
ENV VNC_COL_DEPTH=24
ENV VNC_VIEW_ONLY=false

# Install system packages and dependencies
RUN apt-get update && apt-get install -y \
    # VNC and desktop environment
    tigervnc-standalone-server \
    tigervnc-common \
    tigervnc-xorg-extension \
    xfce4 \
    xfce4-goodies \
    xfce4-terminal \
    # Web browsers will be installed separately
    # File managers and utilities
    thunar \
    thunar-archive-plugin \
    thunar-media-tags-plugin \
    file-roller \
    # Development tools
    git \
    curl \
    wget \
    vim \
    nano \
    htop \
    tree \
    unzip \
    zip \
    # Network tools
    net-tools \
    iputils-ping \
    openssh-server \
    # Media and graphics
    vlc \
    gimp \
    # Text editors
    gedit \
    # System utilities
    dbus-x11 \
    sudo \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release \
    # NoVNC for web-based VNC access
    novnc \
    websockify \
    # Python and development
    python3 \
    python3-pip \
    build-essential \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install additional development tools
RUN apt-get update && \
    # Install snap for VS Code (alternative method)
    apt-get install -y snapd && \
    # Install additional editors
    apt-get install -y emacs-nox && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Create ubuntu user with sudo privileges
RUN useradd -m -s /bin/bash ubuntu && \
    echo "ubuntu:$PASSWORD" | chpasswd && \
    usermod -aG sudo ubuntu && \
    echo "ubuntu ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Install Docker CLI (static binary)
RUN cd /tmp && \
    wget -q https://download.docker.com/linux/static/stable/x86_64/docker-24.0.7.tgz && \
    tar xzf docker-24.0.7.tgz && \
    cp docker/docker /usr/local/bin/ && \
    chmod +x /usr/local/bin/docker && \
    rm -rf docker docker-24.0.7.tgz

# Create docker group and add ubuntu user
RUN groupadd docker && \
    usermod -aG docker ubuntu

# Install proper browsers (Firefox and Google Chrome)
RUN apt-get update && \
    # Add Mozilla PPA for Firefox
    apt-get install -y software-properties-common && \
    add-apt-repository -y ppa:mozillateam/ppa && \
    echo 'Package: *\nPin: release o=LP-PPA-mozillateam\nPin-Priority: 1001' > /etc/apt/preferences.d/mozilla-firefox && \
    # Add Google Chrome repository
    wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | apt-key add - && \
    echo 'deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main' > /etc/apt/sources.list.d/google-chrome.list && \
    # Update and install browsers
    apt-get update && \
    apt-get install -y firefox google-chrome-stable && \
    # Install browser dependencies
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
        xdg-utils && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Set up VNC directory and configuration
RUN mkdir -p /home/ubuntu/.vnc && \
    chown -R ubuntu:ubuntu /home/ubuntu/.vnc

# Create comprehensive startup script with verification
RUN echo '#!/bin/bash\n\
set -e\n\
echo "🚀 Starting Ubuntu Desktop Environment..."\n\
\n\
# Fix Docker permissions on startup\n\
echo "🐳 Setting up Docker permissions..."\n\
if [ -S /var/run/docker.sock ]; then\n\
    sudo chown root:docker /var/run/docker.sock\n\
    sudo chmod 660 /var/run/docker.sock\n\
    echo "✅ Docker socket permissions fixed"\n\
else\n\
    echo "⚠️  Docker socket not found - Docker may not be available"\n\
fi\n\
\n\
# Ensure user is in docker group\n\
sudo usermod -aG docker ubuntu 2>/dev/null || true\n\
\n\
# Verify all tools are working\n\
echo "🔍 Verifying tools..."\n\
docker --version > /dev/null 2>&1 && echo "✅ Docker CLI working" || echo "❌ Docker CLI failed"\n\
firefox --version > /dev/null 2>&1 && echo "✅ Firefox working" || echo "❌ Firefox failed"\n\
google-chrome-stable --version > /dev/null 2>&1 && echo "✅ Google Chrome working" || echo "❌ Google Chrome failed"\n\
which sudo > /dev/null 2>&1 && echo "✅ Sudo available" || echo "❌ Sudo missing"\n\
\n\
# Set up environment\n\
export USER=ubuntu\n\
export HOME=/home/ubuntu\n\
export DISPLAY=:1\n\
cd /home/ubuntu\n\
\n\
# Start VNC server\n\
echo "🖥️  Starting VNC server..."\n\
vncserver -kill :1 > /dev/null 2>&1 || true\n\
vncserver :1 -geometry $RESOLUTION -depth $VNC_COL_DEPTH -localhost no\n\
\n\
# Start websockify for web access\n\
echo "🌐 Starting web interface..."\n\
websockify --web=/usr/share/novnc/ 80 localhost:5901' > /usr/local/bin/start-vnc.sh && \
    chmod +x /usr/local/bin/start-vnc.sh

# Create VNC password file
RUN mkdir -p /home/ubuntu/.vnc && \
    echo "$PASSWORD" | vncpasswd -f > /home/ubuntu/.vnc/passwd && \
    chmod 600 /home/ubuntu/.vnc/passwd && \
    chown -R ubuntu:ubuntu /home/ubuntu/.vnc

# Create xstartup file for VNC with proper XFCE4 configuration
RUN echo '#!/bin/bash\n\
unset SESSION_MANAGER\n\
unset DBUS_SESSION_BUS_ADDRESS\n\
export XKL_XMODMAP_DISABLE=1\n\
export XDG_CURRENT_DESKTOP=XFCE\n\
export XDG_SESSION_DESKTOP=xfce\n\
export DESKTOP_SESSION=xfce\n\
exec startxfce4' > /home/ubuntu/.vnc/xstartup && \
    chmod +x /home/ubuntu/.vnc/xstartup && \
    chown ubuntu:ubuntu /home/ubuntu/.vnc/xstartup

# Create desktop directories and sample files
RUN mkdir -p /home/ubuntu/Desktop /home/ubuntu/Documents /home/ubuntu/Downloads /workspace && \
    chown -R ubuntu:ubuntu /home/ubuntu/Desktop /home/ubuntu/Documents /home/ubuntu/Downloads /workspace

# Create browser launcher scripts
RUN echo '#!/bin/bash\n\
export DISPLAY=:1\n\
export MOZ_X11_EGL=1\n\
export MOZ_DISABLE_RDD_SANDBOX=1\n\
firefox --no-sandbox --disable-dev-shm-usage --disable-gpu --disable-software-rasterizer --disable-web-security --allow-running-insecure-content \$@' > /home/ubuntu/Desktop/launch-firefox.sh && \
    chmod +x /home/ubuntu/Desktop/launch-firefox.sh && \
    echo '#!/bin/bash\n\
export DISPLAY=:1\n\
google-chrome-stable --no-sandbox --disable-dev-shm-usage --disable-gpu --disable-software-rasterizer --disable-extensions --disable-plugins --disable-web-security --allow-running-insecure-content --ignore-certificate-errors --disable-features=VizDisplayCompositor \$@' > /home/ubuntu/Desktop/launch-chrome.sh && \
    chmod +x /home/ubuntu/Desktop/launch-chrome.sh && \
    chown ubuntu:ubuntu /home/ubuntu/Desktop/launch-*.sh

# Create desktop shortcuts
RUN echo '[Desktop Entry]\n\
Version=1.0\n\
Type=Application\n\
Name=Firefox\n\
Comment=Web Browser\n\
Exec=/home/ubuntu/Desktop/launch-firefox.sh\n\
Icon=firefox\n\
Path=\n\
Terminal=false\n\
StartupNotify=false' > /home/ubuntu/Desktop/firefox.desktop && \
    chmod +x /home/ubuntu/Desktop/firefox.desktop

RUN echo '[Desktop Entry]\n\
Version=1.0\n\
Type=Application\n\
Name=Terminal\n\
Comment=Terminal Emulator\n\
Exec=xfce4-terminal\n\
Icon=utilities-terminal\n\
Path=\n\
Terminal=false\n\
StartupNotify=false' > /home/ubuntu/Desktop/terminal.desktop && \
    chmod +x /home/ubuntu/Desktop/terminal.desktop

RUN echo '[Desktop Entry]\n\
Version=1.0\n\
Type=Application\n\
Name=File Manager\n\
Comment=File Manager\n\
Exec=thunar\n\
Icon=system-file-manager\n\
Path=\n\
Terminal=false\n\
StartupNotify=false' > /home/ubuntu/Desktop/filemanager.desktop && \
    chmod +x /home/ubuntu/Desktop/filemanager.desktop

# Create Emacs desktop shortcut
RUN echo '[Desktop Entry]\n\
Version=1.0\n\
Type=Application\n\
Name=Emacs Editor\n\
Comment=Text Editor\n\
Exec=xfce4-terminal -e emacs\n\
Icon=emacs\n\
Path=\n\
Terminal=false\n\
StartupNotify=false' > /home/ubuntu/Desktop/emacs.desktop && \
    chmod +x /home/ubuntu/Desktop/emacs.desktop

# Create Google Chrome desktop shortcut
RUN echo '[Desktop Entry]\n\
Version=1.0\n\
Type=Application\n\
Name=Google Chrome\n\
Comment=Web Browser\n\
Exec=/home/ubuntu/Desktop/launch-chrome.sh\n\
Icon=google-chrome\n\
Path=\n\
Terminal=false\n\
StartupNotify=false' > /home/ubuntu/Desktop/chrome.desktop && \
    chmod +x /home/ubuntu/Desktop/chrome.desktop

# Create comprehensive system check script on desktop
RUN echo '#!/bin/bash\n\
echo "🔍 System Status Check"\n\
echo "======================="\n\
echo ""\n\
echo "🐳 Docker Status:"\n\
echo "Docker version: $(docker --version 2>/dev/null || echo "Not available")"\n\
if docker info > /dev/null 2>&1; then\n\
    echo "✅ Docker daemon accessible"\n\
    echo "Available images: $(docker images --format "table {{.Repository}}:{{.Tag}}" 2>/dev/null | wc -l) images"\n\
else\n\
    echo "❌ Docker daemon not accessible"\n\
fi\n\
echo ""\n\
echo "🌐 Browser Status:"\n\
firefox --version > /dev/null 2>&1 && echo "✅ Firefox: $(firefox --version)" || echo "❌ Firefox not working"\n\
google-chrome-stable --version > /dev/null 2>&1 && echo "✅ Google Chrome: $(google-chrome-stable --version)" || echo "❌ Google Chrome not working"\n\
echo ""\n\
echo "🛠️ Development Tools:"\n\
for tool in sudo git vim nano emacs gedit; do\n\
    which $tool > /dev/null 2>&1 && echo "✅ $tool available" || echo "❌ $tool missing"\n\
done\n\
echo ""\n\
echo "🖥️ Desktop Environment:"\n\
echo "Display: $DISPLAY"\n\
echo "Desktop shortcuts:"\n\
ls -1 /home/ubuntu/Desktop/*.desktop 2>/dev/null | sed "s|/home/ubuntu/Desktop/||" | sed "s/^/  ✅ /" || echo "  ❌ No desktop shortcuts found"\n\
echo ""\n\
echo "🚀 All systems check complete!"\n\
read -p "Press Enter to close..."' > /home/ubuntu/Desktop/system-check.sh && \
    chmod +x /home/ubuntu/Desktop/system-check.sh

# Set ownership for all ubuntu user files
RUN chown -R ubuntu:ubuntu /home/ubuntu

# Configure SSH (optional)
RUN mkdir /var/run/sshd && \
    echo 'root:screencast' | chpasswd && \
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's@session\s*required\s*pam_loginuid.so@session optional pam_loginuid.so@g' /etc/pam.d/sshd

# Expose ports
EXPOSE 80 5901 22

# Switch to ubuntu user
USER ubuntu
WORKDIR /home/ubuntu

# Set the entrypoint
CMD ["/usr/local/bin/start-vnc.sh"]
