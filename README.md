# Drupal SaaS Learning Project

## Quick Start

1. **Start the Docker containers:**
   ```bash
   docker-compose up -d
   ```

2. **Access Drupal:**
   - Drupal: http://localhost:8080
   - phpMyAdmin: http://localhost:8081

3. **Install Drupal:**
   - Visit http://localhost:8080
   - Follow the installation wizard
   - Database credentials are pre-configured:
     - Database name: `drupal`
     - Username: `drupal`
     - Password: `drupal`
     - Host: `db`

## What You'll Learn

### 1. Creating Tables (Content Types)
- Create custom content types for your SaaS data
- Add fields (text, numbers, dates, references, etc.)
- Understand Drupal's entity system

### 2. Building Views
- Create tabular displays of your data
- Add filters, sorting, and pagination
- Build contextual filters for dynamic reports
- Create blocks and pages from views

### 3. Generating Reports
- Summary reports with aggregation
- Exportable data tables (CSV, Excel)
- Charts and graphs (with modules)
- User-specific reports with permissions

### 4. SaaS Features
- Multi-user roles and permissions
- Content access control
- Custom workflows
- Data ownership and visibility

## Next Steps

After installation, we'll:
1. Enable necessary modules (Views, Views UI, etc.)
2. Create your first content type (e.g., "Products", "Customers", "Orders")
3. Build your first view/report
4. Customize based on your SaaS use case

## Useful Commands

```bash
# Start containers
docker-compose up -d

# Stop containers
docker-compose down

# View logs
docker-compose logs -f drupal

# Restart containers
docker-compose restart

# Access Drupal container
docker-compose exec drupal bash
```

## Directory Structure

- `/drupal` - Drupal codebase (auto-populated on first run)
- `/modules` - Your custom modules
- `/db_data` - MySQL database files (persistent)
