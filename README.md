# x86 Ubuntu GUI Desktop with VNC

This Docker Compose setup provides a complete x86 Linux emulation environment with a GUI desktop accessible through VNC, including web browsers, terminal, and file management capabilities.

## Features

- **x86 Linux Emulation**: Runs Ubuntu 22.04 LTS with x86_64 architecture
- **Desktop Environment**: XFCE4 desktop with full GUI support
- **Web Browsers**: Firefox and Chromium pre-installed
- **File Management**: Thunar file manager with plugins
- **Terminal Access**: XFCE4 Terminal with full shell capabilities
- **VNC Access**: Both web-based (noVNC) and native VNC client support
- **Development Tools**: Git, Python, text editors, and build tools
- **Persistent Storage**: Separate volumes for workspace, downloads, documents, and desktop

## Quick Start

1. **Build and start the container:**
   ```bash
   docker-compose up -d --build
   ```

2. **Access the desktop:**
   - **Web Browser**: Open http://localhost:6080 in your browser
   - **Native VNC Client**: Connect to `localhost:5901` with password `vncpass`

3. **Stop the container:**
   ```bash
   docker-compose down
   ```

## Configuration

Edit the `.env` file to customize settings:

- `VNC_PASSWORD`: Password for VNC access (default: vncpass)
- `RESOLUTION`: Desktop resolution (default: 1920x1080)
- `VNC_COL_DEPTH`: Color depth (default: 24)
- `VNC_VIEW_ONLY`: Set to true for read-only access (default: false)

## Available Applications

### Pre-installed Desktop Applications:
- **Firefox**: Full-featured web browser
- **Chromium**: Alternative web browser
- **Terminal**: XFCE4 Terminal for command-line access
- **File Manager**: Thunar with archive and media plugins
- **Text Editors**: Gedit, Vim, Nano
- **Media**: VLC media player, GIMP image editor
- **Development**: Git, Python3, build tools

### Desktop Shortcuts:
- Firefox Browser
- Terminal
- File Manager

## File System Structure

The container includes several persistent volumes:

- `/workspace`: General workspace directory
- `/home/ubuntu/Downloads`: Download directory
- `/home/ubuntu/Documents`: Documents directory  
- `/home/ubuntu/Desktop`: Desktop files and shortcuts

## Network Access

The container exposes the following ports:

- **6080**: noVNC web interface (HTTP)
- **5901**: VNC server (native VNC clients)
- **22**: SSH access (optional, for advanced users)

## Usage Tips

1. **Installing Additional Software**: Use the terminal to install packages with `sudo apt install <package-name>`

2. **File Transfer**: 
   - Use the web browser to download files
   - Copy files to/from the persistent volumes
   - Use SSH/SCP for file transfer (if SSH is enabled)

3. **Performance**: 
   - The container uses x86 emulation on ARM systems, which may be slower
   - Adjust resolution and color depth for better performance if needed
   - Use `shm_size: 2gb` for better browser performance

4. **Customization**:
   - Modify the Dockerfile to add more applications
   - Update docker-compose.yml to change port mappings or add volumes
   - Edit .env file for different VNC settings

## Troubleshooting

- **Connection Issues**: Ensure ports 6080 and 5901 are not in use by other applications
- **Performance**: Lower the resolution or color depth in .env file
- **Password Issues**: Check the VNC_PASSWORD in .env file
- **Display Problems**: Restart the container: `docker-compose restart`

## Security Notes

- Change the default VNC password in production environments
- The container runs with limited privileges for security
- SSH access is disabled by default (can be enabled if needed)

## Development

To modify the setup:

1. Edit the Dockerfile to add/remove applications
2. Update docker-compose.yml for configuration changes
3. Rebuild with: `docker-compose up -d --build`
