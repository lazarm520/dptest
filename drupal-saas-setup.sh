#!/bin/bash

# Drupal SaaS Learning Setup Script
# This script automates the next steps after Docker is running

echo "🚀 Starting Drupal SaaS Learning Setup..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored messages
print_message() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    print_error "Docker is not running. Please start Docker first."
    exit 1
fi

print_message "Docker is running"

# Check if Drupal container is running
if ! docker ps | grep -q drupal; then
    print_warning "Drupal container is not running. Starting it now..."
    docker-compose up -d
    sleep 5
fi

print_message "Drupal container is running"

# Wait for Drupal to be ready
echo "⏳ Waiting for Drupal to be ready..."
max_attempts=30
attempt=0

while [ $attempt -lt $max_attempts ]; do
    if curl -s http://localhost:8080 | grep -q "Drupal"; then
        print_message "Drupal is ready!"
        break
    fi
    attempt=$((attempt + 1))
    sleep 2
done

if [ $attempt -eq $max_attempts ]; then
    print_error "Drupal took too long to start. Please check the logs."
    exit 1
fi

# Enable required modules for SaaS functionality
print_message "Enabling required Drupal modules..."

# List of modules to enable
modules=(
    "views_ui"
    "field_ui"
    "options"
    "list"
    "number"
    "text"
    "datetime"
    "entity_reference"
    "user"
    "node"
    "block"
    "system"
)

# Enable modules using Drush if available, otherwise provide manual instructions
if docker exec drupal drush status > /dev/null 2>&1; then
    print_message "Drush detected, enabling modules..."
    docker exec drupal drush en -y "${modules[@]}"
    print_message "Modules enabled successfully!"
else
    print_warning "Drush not detected. You can enable these modules manually:"
    echo "   1. Go to http://localhost:8080/admin/modules"
    echo "   2. Enable the following modules:"
    for module in "${modules[@]}"; do
        echo "      - $module"
    done
fi

# Create a sample content type for SaaS data
print_message "Creating sample 'Business Data' content type..."

# Provide instructions for creating content type
cat << EOF

📋 Next Steps - Manual Configuration:

1. INSTALL DRUPAL (if not already done):
   - Visit: http://localhost:8080
   - Choose 'Standard' installation profile
   - Database name: drupal
   - Database user: drupal
   - Database password: drupal
   - Host: mysql

2. CREATE CONTENT TYPE (Database Table equivalent):
   - Go to: http://localhost:8080/admin/structure/types/add
   - Name: "Business Record"
   - Type: "business_record"
   - Add fields:
     * Company Name (Text field)
     * Revenue (Number field)
     * Status (List field: Active, Inactive, Pending)
     * Created Date (Date field)
     * Category (Entity reference or Text field)

3. CREATE A VIEW (Report/Table):
   - Go to: http://localhost:8080/admin/structure/views/add
   - View name: "Business Reports"
   - Show: "Content" of type "Business Record"
   - Create a page: Yes
   - Path: business-reports
   - Display format: Table
   - Add fields: Company Name, Revenue, Status, Created Date
   - Add filters: Status, Date range
   - Add sorting: By Revenue (descending)

4. ADD SAMPLE DATA:
   - Go to: http://localhost:8080/node/add/business-record
   - Create 5-10 sample records with different values

5. EXPLORE SAAS FEATURES:
   - User Roles: http://localhost:8080/admin/people/roles
   - Permissions: http://localhost:8080/admin/people/permissions
   - Create roles like: "Data Viewer", "Data Editor", "Admin"

EOF

# Create a quick reference file
cat > drupal-saas-cheatsheet.md << 'EOF'
# Drupal SaaS Learning Cheatsheet

## Quick URLs
- Drupal Site: http://localhost:8080
- phpMyAdmin: http://localhost:8081
- Admin Dashboard: http://localhost:8080/admin
- Content Types: http://localhost:8080/admin/structure/types
- Views: http://localhost:8080/admin/structure/views
- Users/Roles: http://localhost:8080/admin/people

## Key Concepts
- **Content Types** = Database Tables
- **Fields** = Table Columns
- **Nodes** = Table Rows
- **Views** = Queries/Reports
- **Blocks** = UI Components
- **Roles/Permissions** = Access Control

## Common Drush Commands
```bash
# Enter Drupal container
docker exec -it drupal bash

# Run Drush commands
docker exec drupal drush status
docker exec drush drush en views_ui -y
docker exec drupal drush cr (clear cache)
docker exec drupal drush uli (get admin login link)
```

## SaaS Features to Explore
1. Multi-tenant data separation
2. User role-based access
3. Custom workflows
4. Data export/import
5. Automated reports
6. API endpoints (with JSON:API module)
EOF

print_message "Created drupal-saas-cheatsheet.md with quick reference"

echo ""
echo "🎉 Setup complete! Follow the manual steps above to continue learning."
echo "📄 Check drupal-saas-cheatsheet.md for quick reference."
echo ""
echo "Need help with any specific step? Just ask!"
