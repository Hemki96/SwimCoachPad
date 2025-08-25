#!/bin/bash

# SwimCoachPad Project Setup Script
# This script sets up the development environment

set -e

echo "🏊 Setting up SwimCoachPad development environment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    echo "${RED}❌ Homebrew is not installed. Please install it first: https://brew.sh${NC}"
    exit 1
fi

echo "${BLUE}📦 Installing development tools...${NC}"

# Install SwiftLint
if ! command -v swiftlint &> /dev/null; then
    echo "${YELLOW}Installing SwiftLint...${NC}"
    brew install swiftlint
else
    echo "${GREEN}✅ SwiftLint is already installed${NC}"
fi

# Install SwiftFormat
if ! command -v swiftformat &> /dev/null; then
    echo "${YELLOW}Installing SwiftFormat...${NC}"
    brew install swiftformat
else
    echo "${GREEN}✅ SwiftFormat is already installed${NC}"
fi

# Make sure Git hooks are executable
echo "${BLUE}🔧 Setting up Git hooks...${NC}"
chmod +x .git/hooks/pre-commit

# Run initial formatting
echo "${BLUE}🎨 Running initial code formatting...${NC}"
if [ -d "SwimCoachPad" ]; then
    find SwimCoachPad -name "*.swift" -exec swiftformat {} \;
    echo "${GREEN}✅ Code formatted successfully${NC}"
fi

# Verify project structure
echo "${BLUE}📁 Verifying project structure...${NC}"
REQUIRED_DIRS=("SwimCoachPad/App" "SwimCoachPad/Features" "SwimCoachPad/Core" "SwimCoachPad/Tests")

for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo "${GREEN}✅ $dir exists${NC}"
    else
        echo "${RED}❌ $dir is missing${NC}"
        exit 1
    fi
done

echo "${GREEN}🎉 SwimCoachPad development environment setup complete!${NC}"
echo ""
echo "Next steps:"
echo "1. Open SwimCoachPad.xcodeproj in Xcode"
echo "2. Build and run the project"
echo "3. Start coding! 🚀"
echo ""
echo "Useful commands:"
echo "• swiftlint lint --config .swiftlint.yml"
echo "• swiftformat . --config .swiftformat"
echo "• git commit (will automatically run pre-commit hooks)"
