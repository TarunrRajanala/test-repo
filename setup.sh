#!/bin/bash

# Hello World Demo Setup Script for sqlc-gen-python
# This script sets up the environment and generates the Python code

set -e

echo "🚀 Setting up sqlc-gen-python Hello World Demo"
echo "=============================================="

# Check if sqlc is installed
if ! command -v sqlc &> /dev/null; then
    echo "❌ sqlc is not installed. Please install it first:"
    echo "   macOS: brew install sqlc"
    echo "   Linux: curl -L https://github.com/sqlc-dev/sqlc/releases/latest/download/sqlc_linux_amd64.tar.gz | tar xz && sudo mv sqlc /usr/local/bin/"
    echo "   Windows: Download from https://github.com/sqlc-dev/sqlc/releases"
    exit 1
fi

echo "✅ sqlc is installed"

# Check if Python is available
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed. Please install Python 3.8+ first."
    exit 1
fi

echo "✅ Python 3 is available"

# Install Python dependencies
echo "📦 Installing Python dependencies..."
pip3 install -r requirements.txt

echo "✅ Dependencies installed"

# Generate Python code
echo "🔧 Generating Python code from SQL queries and existing database schema..."
sqlc generate

if [ -d "generated" ]; then
    echo "✅ Python code generated successfully"
    echo "   Generated files:"
    ls -la generated/
else
    echo "❌ Failed to generate Python code"
    exit 1
fi

# Check if DATABASE_URL is set
if [ -z "$DATABASE_URL" ]; then
    echo "⚠️  DATABASE_URL environment variable is not set"
    echo "   Please set it to your PostgreSQL connection string:"
    echo "   export DATABASE_URL='postgresql://username:password@localhost:5432/demo_db'"
    echo ""
    echo "   Or create a .env file with:"
    echo "   DATABASE_URL=postgresql://username:password@localhost:5432/demo_db"
fi

echo ""
echo "🎉 Setup completed successfully!"
echo ""
echo "Next steps:"
echo "1. Set your DATABASE_URL environment variable to point to your existing database"
echo "   export DATABASE_URL='postgresql://username:password@localhost:5432/your_database'"
echo ""
echo "2. Update the test_write.py file with valid agency_id and provider_id from your database"
echo ""
echo "3. Run the write test:"
echo "   python3 test_write.py"
echo ""
echo "Happy coding! 🚀"
