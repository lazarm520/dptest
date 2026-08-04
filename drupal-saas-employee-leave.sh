#!/bin/bash

# Drupal SaaS Setup Script for Employee & Leave Request System
# This script sets up content types, fields, views, and roles for an employee leave management system

set -e

DRUPAL_URL="http://localhost:8080"
DRUSH_CMD="docker exec -it drupal_web_1 drush --root=/var/www/html/web"

echo "=========================================="
echo "Drupal SaaS: Employee & Leave Request Setup"
echo "=========================================="
echo ""

# Check if Drupal container is running
echo "Checking Docker containers..."
if ! docker ps | grep -q drupal_web_1; then
    echo "❌ Drupal container is not running. Please run: docker-compose up -d"
    exit 1
fi

echo "✅ Drupal container is running"
echo ""

# Wait for Drupal to be ready
echo "Waiting for Drupal to be ready..."
sleep 5

# Enable required modules
echo "Enabling required modules..."
$DRUSH_CMD en views_ui field_ui options -y

echo "✅ Modules enabled"
echo ""

# Create Employee Content Type
echo "Creating Employee content type..."
$DRUSH_CMD ct-create employee --name="Employee" --description="Employee records for leave management"

echo "✅ Employee content type created"
echo ""

# Add fields to Employee content type
echo "Adding fields to Employee content type..."

# Employee ID (auto-generated, but we'll add a display field)
$DRUSH_CMD field-create node employee field_employee_id --type=string --label="Employee ID" --required=1
$DRUSH_CMD field-settings node employee field_employee_id --property=length --value=20

# Full Name
$DRUSH_CMD field-create node employee field_full_name --type=string --label="Full Name" --required=1

# Email
$DRUSH_CMD field-create node employee field_email --type=email --label="Email Address" --required=1

# Department
$DRUSH_CMD field-create node employee field_department --type=list_text --label="Department"
$DRUSH_CMD field-settings node employee field_department --property=allowed_values --value="HR:Human Resources\nIT:Information Technology\nFIN:Finance\nOPS:Operations\nMKT:Marketing"

# Position/Title
$DRUSH_CMD field-create node employee field_position --type=string --label="Position/Title"

# Hire Date
$DRUSH_CMD field-create node employee field_hire_date --type=date --label="Hire Date"

# Employment Status
$DRUSH_CMD field-create node employee field_employment_status --type=list_text --label="Employment Status"
$DRUSH_CMD field-settings node employee field_employment_status --property=allowed_values --value="active:Active\nprobation:Probation\nsuspended:Suspended\nterminated:Terminated"

# Manager (Entity Reference to another Employee)
$DRUSH_CMD field-create node employee field_manager --type=entity_reference --label="Manager" --target-type=node --target-bundle=employee

echo "✅ Employee fields added"
echo ""

# Create Leave Request Content Type
echo "Creating Leave Request content type..."
$DRUSH_CMD ct-create leave_request --name="Leave Request" --description="Employee leave requests"

echo "✅ Leave Request content type created"
echo ""

# Add fields to Leave Request content type
echo "Adding fields to Leave Request content type..."

# Employee (Entity Reference)
$DRUSH_CMD field-create node leave_request field_leave_employee --type=entity_reference --label="Employee" --target-type=node --target-bundle=employee --required=1

# Leave Type
$DRUSH_CMD field-create node leave_request field_leave_type --type=list_text --label="Leave Type" --required=1
$DRUSH_CMD field-settings node leave_request field_leave_type --property=allowed_values --value="annual:Annual Leave\nsick:Sick Leave\npersonal:Personal Leave\nmaternity:Maternity Leave\npaternity:Paternity Leave\nunpaid:Unpaid Leave\nother:Other"

# Start Date
$DRUSH_CMD field-create node leave_request field_leave_start_date --type=date --label="Start Date" --required=1

# End Date
$DRUSH_CMD field-create node leave_request field_leave_end_date --type=date --label="End Date" --required=1

# Total Days (calculated or manual)
$DRUSH_CMD field-create node leave_request field_leave_days --type=decimal --label="Total Days" --required=1

# Reason/Notes
$DRUSH_CMD field-create node leave_request field_leave_reason --type=text_long --label="Reason/Notes"

# Status
$DRUSH_CMD field-create node leave_request field_leave_status --type=list_text --label="Status" --required=1
$DRUSH_CMD field-settings node leave_request field_leave_status --property=allowed_values --value="pending:Pending\napproved:Approved\nrejected:Rejected\ncancelled:Cancelled"

# Approved By (Entity Reference to User or Employee)
$DRUSH_CMD field-create node leave_request field_approved_by --type=entity_reference --label="Approved By" --target-type=node --target-bundle=employee

# Approval Date
$DRUSH_CMD field-create node leave_request field_approval_date --type=date --label="Approval Date"

# Comments from Approver
$DRUSH_CMD field-create node leave_request field_approval_comments --type=text_long --label="Approval Comments"

echo "✅ Leave Request fields added"
echo ""

# Create Views for Reports
echo "Creating Views for reports..."

# Employee Directory View
cat > /tmp/employee_directory_view.yml << 'EOF'
langcode: en
status: true
dependencies:
  config:
    - node.type.employee
  module:
    - node
    - user
id: employee_directory
label: 'Employee Directory'
module: views
description: 'List of all employees with their details'
tag: ''
base_table: node_field_data
base_field: nid
display:
  default:
    id: default
    display_title: Master
    display_plugin: default
    position: 0
    display_options:
      title: 'Employee Directory'
      fields:
        title:
          id: title
          table: node_field_data
          field: title
          label: 'Employee ID'
          type: string
          settings:
            link_to_entity: true
        field_full_name:
          id: field_full_name
          table: node__field_full_name
          field: field_full_name
          label: 'Full Name'
        field_email:
          id: field_email
          table: node__field_email
          field: field_email
          label: Email
        field_department:
          id: field_department
          table: node__field_department
          field: field_department
          label: Department
        field_position:
          id: field_position
          table: node__field_position
          field: field_position
          label: Position
        field_employment_status:
          id: field_employment_status
          table: node__field_employment_status
          field: field_employment_status
          label: Status
      filters:
        status:
          id: status
          table: node_field_data
          field: status
          value: '1'
          plugin_id: boolean
        type:
          id: type
          table: node_field_data
          field: type
          value: employee
          plugin_id: bundle
      sorts:
        field_full_name:
          id: field_full_name
          table: node__field_full_name
          field: field_full_name
          order: ASC
      style:
        type: table
        options:
          columns:
            title: title
            field_full_name: field_full_name
            field_email: field_email
            field_department: field_department
            field_position: field_position
            field_employment_status: field_employment_status
          default: field_full_name
          info:
            title:
              sortable: true
            field_full_name:
              sortable: true
            field_email:
              sortable: true
            field_department:
              sortable: true
            field_position:
              sortable: true
            field_employment_status:
              sortable: true
      row:
        type: fields
      query:
        type: views_query
      relationships: {}
    cache_metadata:
      max-age: -1
      contexts: ['languages:language_content', 'languages:language_interface', 'url.query_args', 'user']
      tags: {}
  page_1:
    id: page_1
    display_title: Page
    display_plugin: page
    position: 1
    display_options:
      path: employees
      menu:
        menu_name: main
        title: 'Employee Directory'
        weight: 10
EOF

# Leave Requests Report View
cat > /tmp/leave_requests_view.yml << 'EOF'
langcode: en
status: true
dependencies:
  config:
    - node.type.leave_request
  module:
    - node
    - user
id: leave_requests_report
label: 'Leave Requests Report'
module: views
description: 'Report of all leave requests with filtering and sorting'
tag: ''
base_table: node_field_data
base_field: nid
display:
  default:
    id: default
    display_title: Master
    display_plugin: default
    position: 0
    display_options:
      title: 'Leave Requests Report'
      fields:
        title:
          id: title
          table: node_field_data
          field: title
          label: 'Request ID'
          type: string
          settings:
            link_to_entity: true
        field_leave_employee:
          id: field_leave_employee
          table: node__field_leave_employee
          field: field_leave_employee
          label: Employee
          type: entity_reference_label
        field_leave_type:
          id: field_leave_type
          table: node__field_leave_type
          field: field_leave_type
          label: 'Leave Type'
        field_leave_start_date:
          id: field_leave_start_date
          table: node__field_leave_start_date
          field: field_leave_start_date
          label: 'Start Date'
          type: date_default
        field_leave_end_date:
          id: field_leave_end_date
          table: node__field_leave_end_date
          field: field_leave_end_date
          label: 'End Date'
          type: date_default
        field_leave_days:
          id: field_leave_days
          table: node__field_leave_days
          field: field_leave_days
          label: 'Total Days'
        field_leave_status:
          id: field_leave_status
          table: node__field_leave_status
          field: field_leave_status
          label: Status
        field_approved_by:
          id: field_approved_by
          table: node__field_approved_by
          field: field_approved_by
          label: 'Approved By'
          type: entity_reference_label
      filters:
        status:
          id: status
          table: node_field_data
          field: status
          value: '1'
          plugin_id: boolean
        type:
          id: type
          table: node_field_data
          field: type
          value: leave_request
          plugin_id: bundle
        field_leave_status:
          id: field_leave_status
          table: node__field_leave_status
          field: field_leave_status
          plugin_id: list_field
          operator: in
          expose:
            identifier: status
            label: Status
            multiple: true
            remember_roles:
              authenticated: authenticated
        field_leave_type:
          id: field_leave_type
          table: node__field_leave_type
          field: field_leave_type
          plugin_id: list_field
          operator: in
          expose:
            identifier: type
            label: 'Leave Type'
            multiple: true
            remember_roles:
              authenticated: authenticated
        field_leave_start_date:
          id: field_leave_start_date
          table: node__field_leave_start_date
          field: field_leave_start_date
          plugin_id: date
          operator: '>='
          expose:
            identifier: start_date
            label: 'Start Date From'
        field_leave_end_date:
          id: field_leave_end_date
          table: node__field_leave_end_date
          field: field_leave_end_date
          plugin_id: date
          operator: '<='
          expose:
            identifier: end_date
            label: 'End Date To'
      sorts:
        field_leave_start_date:
          id: field_leave_start_date
          table: node__field_leave_start_date
          field: field_leave_start_date
          order: DESC
      style:
        type: table
        options:
          columns:
            title: title
            field_leave_employee: field_leave_employee
            field_leave_type: field_leave_type
            field_leave_start_date: field_leave_start_date
            field_leave_end_date: field_leave_end_date
            field_leave_days: field_leave_days
            field_leave_status: field_leave_status
            field_approved_by: field_approved_by
          default: field_leave_start_date
          info:
            title:
              sortable: true
            field_leave_employee:
              sortable: true
            field_leave_type:
              sortable: true
            field_leave_start_date:
              sortable: true
            field_leave_end_date:
              sortable: true
            field_leave_days:
              sortable: true
            field_leave_status:
              sortable: true
            field_approved_by:
              sortable: true
      row:
        type: fields
      query:
        type: views_query
      relationships: {}
      exposed_form:
        type: basic
        options:
          submit_button: Filter
          reset_button: true
          reset_button_label: Reset
          exposed_sorts_label: 'Sort by'
          expose_sort_order: true
          sort_asc_label: Asc
          sort_desc_label: Desc
    cache_metadata:
      max-age: -1
      contexts: ['languages:language_content', 'languages:language_interface', 'url.query_args', 'user']
      tags: {}
  page_1:
    id: page_1
    display_title: Page
    display_plugin: page
    position: 1
    display_options:
      path: leave-requests
      menu:
        menu_name: main
        title: 'Leave Requests'
        weight: 20
  summary_1:
    id: summary_1
    display_title: 'Summary by Status'
    display_plugin: summary
    position: 2
    display_options:
      title: 'Leave Summary by Status'
      style:
        type: summary
      defaults:
        style: false
      path: leave-requests/summary
EOF

# Import the views
echo "Importing Employee Directory view..."
$DRUSH_CMD cim --source=/tmp -y 2>/dev/null || echo "Note: Config import may need to be done via UI if directories don't match"

echo "✅ Views configuration files created"
echo ""

# Create User Roles
echo "Creating user roles..."
$DRUSH_CMD role-create employee --label="Employee"
$DRUSH_CMD role-create manager --label="Manager"
$DRUSH_CMD role-create hr_admin --label="HR Admin"

echo "✅ User roles created"
echo ""

# Set up permissions (basic structure)
echo "Setting up basic permissions..."

# Employee permissions
$DRUSH_CMD role-perm employee 'access content' 'view own unpublished content' 'create leave_request content' 'edit own leave_request content' 'delete own leave_request content'

# Manager permissions
$DRUSH_CMD role-perm manager 'access content' 'view own unpublished content' 'create leave_request content' 'edit own leave_request content' 'delete own leave_request content' 'approve leave requests'

# HR Admin permissions
$DRUSH_CMD role-perm hr_admin 'access content' 'administer nodes' 'create employee content' 'edit any employee content' 'delete any employee content' 'create leave_request content' 'edit any leave_request content' 'delete any leave_request content' 'administer users'

echo "✅ Permissions configured"
echo ""

# Create sample content structure guide
cat > /workspace/EMPLOYEE_LEAVE_GUIDE.md << 'EOF'
# Employee Leave Management System - Quick Start Guide

## Overview
Your Drupal SaaS now has the foundation for an Employee Leave Management System with:
- **Employee** content type for storing employee records
- **Leave Request** content type for managing leave applications
- Pre-built views for reporting
- User roles with appropriate permissions

## Next Steps

### 1. Complete Drupal Installation
If you haven't already:
1. Visit http://localhost:8080
2. Choose "Standard" installation profile
3. Use these database settings:
   - Database name: `drupal`
   - Username: `drupal`
   - Password: `drupal`
   - Host: `mysql`
   - Port: `3306`

### 2. Run the Setup Script
```bash
./drupal-saas-employee-leave.sh
```

### 3. Create Your First Employee
1. Go to http://localhost:8080/node/add/employee
2. Fill in the employee details:
   - Employee ID (e.g., EMP001)
   - Full Name
   - Email Address
   - Department (select from dropdown)
   - Position/Title
   - Hire Date
   - Employment Status
   - Manager (optional, reference another employee)

### 4. Submit a Leave Request
1. Go to http://localhost:8080/node/add/leave-request
2. Select the employee
3. Choose leave type
4. Set start and end dates
5. Enter total days
6. Add reason/notes
7. Set status to "Pending"

### 5. View Reports
- **Employee Directory**: http://localhost:8080/employees
- **Leave Requests Report**: http://localhost:8080/leave-requests
- **Leave Summary**: http://localhost:8080/leave-requests/summary

### 6. Manage Users and Roles
Create user accounts and assign roles:
- **Employee**: Can create and manage their own leave requests
- **Manager**: Can approve/reject leave requests
- **HR Admin**: Full access to all employee and leave data

## Customization Ideas

### Add More Fields
- Add vacation balance tracking
- Add attachment field for medical certificates
- Add workflow states for multi-level approval

### Enhance Views
- Add charts/graphs using Views Charts module
- Create calendar view for leave planning
- Add export to CSV/PDF functionality

### Advanced Features
- Implement email notifications for leave approvals
- Create dashboard with leave statistics
- Set up automated leave balance calculations
- Add REST API endpoints for mobile apps

## Useful Drush Commands

```bash
# List all content types
drush ct-list

# List all fields for a content type
drush field-info --bundle=employee

# Clear cache
drush cr

# Export configuration
drush config-export

# Import configuration
drush config-import
```

## Troubleshooting

### Views Not Showing Up
1. Clear cache: `drush cr`
2. Rebuild the view via UI at /admin/structure/views

### Permission Issues
1. Check role permissions at /admin/people/permissions
2. Ensure users have proper roles assigned

### Field Display Issues
1. Go to /admin/structure/types/manage/[content-type]/display
2. Adjust field visibility and formatting

---
**Created by Drupal SaaS Setup Script**
EOF

echo "✅ Guide created at /workspace/EMPLOYEE_LEAVE_GUIDE.md"
echo ""

echo "=========================================="
echo "🎉 Setup Complete!"
echo "=========================================="
echo ""
echo "Your Employee Leave Management System is ready!"
echo ""
echo "Next steps:"
echo "1. Complete Drupal installation at: $DRUPAL_URL"
echo "2. Run this script after installation: ./drupal-saas-employee-leave.sh"
echo "3. Read the guide: /workspace/EMPLOYEE_LEAVE_GUIDE.md"
echo ""
echo "Key URLs after setup:"
echo "- Employee Directory: $DRUPAL_URL/employees"
echo "- Leave Requests: $DRUPAL_URL/leave-requests"
echo "- Admin Structure: $DRUPAL_URL/admin/structure"
echo ""
echo "Happy building your SaaS! 🚀"
