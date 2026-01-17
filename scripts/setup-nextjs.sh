#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo ""
echo "🎯 Cursor Next.js Rules Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
RULES_DIR="$SCRIPT_DIR/../rules/nextjs"

# Check if rules directory exists
if [ ! -d "$RULES_DIR" ]; then
    echo -e "${RED}❌ Error: Rules directory not found${NC}"
    echo "Expected: $RULES_DIR"
    exit 1
fi

echo "Select architecture mode:"
echo ""
echo "  ${GREEN}1)${NC} Separated Backend (Frontend + External API)"
echo "     - Next.js as frontend only"
echo "     - Backend is separate (NestJS, Express, etc.)"
echo "     - No database connection from Next.js"
echo "     - Recommended for: Large-scale apps, microservices"
echo ""`
echo "  ${GREEN}2)${NC} Monolithic (Next.js + Database)"
echo "     - Next.js handles frontend + backend"
echo "     - Direct database connection"
echo "     - Business logic in Next.js"
echo "     - Recommended for: MVPs, small-medium apps"
echo ""
read -p "Enter choice (1 or 2): " choice

if [ "$choice" = "1" ]; then
    cat "$RULES_DIR/base-rules.md" "$RULES_DIR/separated-rules.md" > .cursorrules
    echo ""
    echo -e "${GREEN}✅ Success!${NC} Cursor rules set to ${YELLOW}SEPARATED${NC} mode"
    echo ""
    echo "📋 Configuration:"
    echo "   • Next.js = Frontend only"
    echo "   • No database connection from Next.js"
    echo "   • API calls to external backend"
    echo "   • Optional BFF layer"
    echo ""
elif [ "$choice" = "2" ]; then
    cat "$RULES_DIR/base-rules.md" "$RULES_DIR/monolithic-rules.md" > .cursorrules
    echo ""
    echo -e "${GREEN}✅ Success!${NC} Cursor rules set to ${YELLOW}MONOLITHIC${NC} mode"
    echo ""
    echo "📋 Configuration:"
    echo "   • Next.js = Full-stack"
    echo "   • Database connection enabled"
    echo "   • API routes for backend logic"
    echo "   • Business logic in Next.js"
    echo ""
else
    echo ""
    echo -e "${RED}❌ Invalid choice${NC}"
    exit 1
fi

echo "📝 .cursorrules file created in: $(pwd)"
echo ""
echo "🚀 You're ready to start coding with Cursor!"
echo ""
echo "Next steps:"
echo "  1. Open this project in Cursor IDE"
echo "  2. Start coding - Cursor will follow these rules"
echo "  3. Use Cmd+K (Mac) or Ctrl+K (Windows) for AI assistance"
echo ""