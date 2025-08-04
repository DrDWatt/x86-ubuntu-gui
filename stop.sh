#!/bin/bash

# x86 Ubuntu GUI Desktop Stop Script

set -e

echo "🛑 Stopping x86 Ubuntu GUI Desktop Environment..."
echo "================================================="

# Check if docker-compose is available
if ! command -v docker-compose > /dev/null 2>&1; then
    echo "❌ Error: docker-compose is not installed or not in PATH."
    exit 1
fi

# Stop the container
echo "🔄 Stopping containers..."
docker-compose down

echo "✅ Desktop environment stopped successfully!"
echo ""
echo "💡 To start again, run: ./start.sh"
echo "🗑️  To remove all data, run: docker-compose down -v"
