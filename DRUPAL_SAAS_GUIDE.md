# Drupal SaaS: Employee & Leave Management System
## Learning Roadmap & Architecture Guide

---

## 1. Executive Summary
This project transforms Drupal from a CMS into a **Local SaaS Application** for managing employees and leave requests. 
Instead of writing SQL `CREATE TABLE` statements, we use Drupal's **Content Types**. Instead of writing `SELECT` queries, we use **Views**.

### Key SaaS Concepts Implemented:
- **Multi-tenancy logic**: Roles (Employee, Manager, HR) restrict data access.
- **Data Structure**: Strongly typed fields (Dates, Emails, References) acting as database columns.
- **Reporting**: Dynamic views with filters, sorting, and aggregation (No code required).
- **Workflow**: State machine (Pending → Approved/Rejected) handled via status fields.

---

## 2. System Architecture (Data Model)

In a traditional SQL app, you would design tables like this. In Drupal, we map them to **Content Types**:

### A. The "Employees" Table
*Drupal Entity: `node` (Bundle: `employee`)*

| SQL Column Concept | Drupal Field | Field Type | Description |
| :--- | :--- | :--- | :--- |
| `id` (PK) | `NID` (Auto) | Integer | Unique Node ID |
| `emp_code` | `field_emp_id` | Text (Unique) | External Employee ID |
| `full_name` | `title` | Text | Default title field |
| `email` | `field_email` | Email | Validated email format |
| `dept` | `field_department` | List (Text) | Dropdown: HR, IT, Finance... |
| `hire_date` | `field_hire_date` | Date | Calendar picker |
| `manager_id` | `field_manager` | Entity Ref | Links to another Employee node |

### B. The "Leave Requests" Table
*Drupal Entity: `node` (Bundle: `leave_request`)*

| SQL Column Concept | Drupal Field | Field Type | Description |
| :--- | :--- | :--- | :--- |
| `id` (PK) | `NID` (Auto) | Integer | Unique Node ID |
| `employee_id` (FK) | `field_employee` | Entity Ref | **Relational Link** to Employee |
| `leave_type` | `field_leave_type` | List (Text) | Annual, Sick, etc. |
| `start_date` | `field_start_date` | Date | From |
| `end_date` | `field_end_date` | Date | To |
| `total_days` | `field_total_days` | Decimal | Calculated or Manual |
| `status` | `field_status` | List (Text) | Pending, Approved, Rejected |
| `approved_by` | `field_approver` | Entity Ref | Link to User (Manager) |

---

## 3. The Script Logic Breakdown

The `drupal-saas-setup.sh` script automates the following logical steps. Understanding this helps you learn how Drupal builds apps programmatically.

### Phase 1: Environment Check
- Verifies Docker containers are running.
- Waits for Drupal to be fully booted (database connection ready).

### Phase 2: Module Installation (The "Plugins")
We enable specific modules to extend core functionality:
- `views_ui`: The graphical interface to build reports.
- `field_ui`: The interface to manage table columns (fields).
- `options`: Provides dropdown/list capabilities.
- `entity_reference`: Allows linking tables (Foreign Keys).

### Phase 3: Schema Creation (Content Types)
The script runs Drush commands (`drush ct`) to define the "Tables":
1. **Create Bundle**: Defines the `employee` and `leave_request` types.
2. **Add Fields**: Injects the columns defined in the architecture above.
3. **Form Display**: Configures how data enters the system (widgets).
4. **View Display**: Configures how data is shown (teasers, full content).

### Phase 4: Reporting Engine (Views)
The script imports configuration to create two main reports:
1. **Employee Directory**: A table showing all active employees, sortable by Department.
2. **Leave Dashboard**: A report showing requests, filterable by Status and Date range.
   - *SaaS Feature*: Only Managers see the "Approve" button; Employees only see their own rows.

### Phase 5: Security & Roles (RBAC)
We create a Role-Based Access Control system:
- **Employee**: Can `create` leave requests, `view` own requests.
- **Manager**: Can `update` leave requests (change status), `view` all requests for their department.
- **HR Admin**: Full `administrator` access to the module.

---

## 4. Learning Roadmap

Follow these stages to master Drupal as a SaaS builder:

### Stage 1: Data Modeling (Days 1-2)
- [ ] Run the setup script.
- [ ] Explore `Structure > Content Types`.
- [ ] Add a new field (e.g., "Phone Number") to the Employee type via UI.
- [ ] Create 5 dummy employees via `Content > Add Content`.

### Stage 2: Relational Data (Days 3-4)
- [ ] Understand **Entity References** (Foreign Keys).
- [ ] Create a Leave Request and link it to an existing Employee.
- [ ] Observe how Drupal prevents linking to non-existent employees (Referential Integrity).

### Stage 3: Building Reports (Views) (Days 5-7)
- [ ] Go to `Structure > Views`.
- [ ] Edit the "Leave Requests" view.
- [ ] **Challenge**: Add a filter to show only "Pending" requests.
- [ ] **Challenge**: Add a "Sort" criterion to show newest requests first.
- [ ] **Challenge**: Change the format from "Table" to "Grid" or "Unformatted List".

### Stage 4: Business Logic & Workflow (Days 8-10)
- [ ] Install the **Workflows** and **Moderation** modules (next step).
- [ ] Configure a state machine: Draft → Submitted → Approved.
- [ ] Set up **Rules** or custom code to send an email when a request is approved.

### Stage 5: Advanced SaaS Features (Days 11+)
- [ ] **Calculated Fields**: Auto-calculate "Total Days" based on Start/End dates.
- [ ] **Charts**: Install `charts` module to visualize leave balance per department.
- [ ] **Export**: Allow users to export reports to CSV/Excel.

---

## 5. Next Steps for You

1.  **Run the Script**: Execute the shell script provided in the previous step.
2.  **Verify Installation**: Log in to Drupal and check `Structure > Content Types`.
3.  **Populate Data**: Create 2 Managers and 5 Employees.
4.  **Test Relations**: Create a leave request for one of the employees.
5.  **Customize**: Try adding a new column (Field) to the Leave Request table via the UI.

Would you like me to generate the **SQL Equivalent** of what Drupal is doing behind the scenes so you can compare the "No-Code" vs "Code" approach?
