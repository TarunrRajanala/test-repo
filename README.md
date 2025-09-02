# Hello World Demo for sqlc-gen-python

This project demonstrates how to use [sqlc-gen-python](https://github.com/sqlc-dev/sqlc-gen-python) to generate type-safe Python code for database operations. The demo focuses on managing email configurations with full CRUD operations.

## 🚀 Features

- **Type-safe database operations** - Generated Python code with full type hints
- **Synchronous and asynchronous support** - Both sync and async database operations
- **Comprehensive CRUD operations** - Create, Read, Update, Delete (soft delete) for email configs
- **Error handling examples** - Proper error handling patterns
- **Concurrent operations** - Async examples with concurrent database operations

## 📋 Prerequisites

- Python 3.8+
- PostgreSQL database
- sqlc CLI tool

## 🛠️ Installation

1. **Install sqlc CLI:**
   ```bash
   # macOS
   brew install sqlc
   
   # Linux
   curl -L https://github.com/sqlc-dev/sqlc/releases/latest/download/sqlc_linux_amd64.tar.gz | tar xz
   sudo mv sqlc /usr/local/bin/
   
   # Windows
   # Download from https://github.com/sqlc-dev/sqlc/releases
   ```

2. **Install Python dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

3. **Update database URL in sqlc.yaml:**
   ```bash
   # Edit sqlc.yaml and update the database URL to point to your database
   # database:
   #   url: "postgresql://username:password@localhost:5432/your_database"
   ```

4. **Set environment variables:**
   ```bash
   export DATABASE_URL="postgresql://username:password@localhost:5432/your_database"
   ```

## 🏗️ Project Structure

```
sqlc-python-demo/
├── sqlc.yaml                 # sqlc configuration
├── schema.sql               # Database schema with email_configs table
├── queries/                 # SQL queries directory
│   └── email_configs.sql    # CRUD operations for email_configs
├── generated/               # Generated Python code (created by sqlc)
├── requirements.txt         # Python dependencies
├── main.py                 # Demo application
└── README.md               # This file
```

## 🔧 Usage

### 1. Generate Python Code

First, generate the type-safe Python code from your SQL queries:

```bash
sqlc generate
```

This will create the `generated/` directory with:
- `models.py` - Pydantic models for your data structures
- `sync.py` - Synchronous database operations
- `async_queries.py` - Asynchronous database operations

### 2. Run the Demo

```bash
python main.py
```

The demo will show:
- ✅ Creating email configurations
- ✅ Reading configurations by UUID, agency, type
- ✅ Updating configurations
- ✅ Soft deleting configurations
- ✅ Activating/deactivating configurations
- ✅ Concurrent async operations
- ✅ Error handling examples

## 📊 Database Schema

The demo uses an `email_configs` table with the following structure:

```sql
CREATE TABLE email_configs (
    id SERIAL PRIMARY KEY,
    uuid TEXT UNIQUE NOT NULL,
    type EmailConfigType NOT NULL DEFAULT 'TRANSACTIONAL',
    agencyId TEXT NOT NULL,
    providerId TEXT NOT NULL,
    ipPoolName TEXT NOT NULL DEFAULT 'default',
    fromEmail TEXT,
    fromDomain TEXT NOT NULL DEFAULT 'send.avtal.com',
    replyToEmail TEXT NOT NULL DEFAULT 'dev@send.avtal.com',
    emailApiKey TEXT,
    createTime TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updateTime TIMESTAMP NOT NULL,
    createTimeL BIGINT NOT NULL,
    updateTimeL BIGINT NOT NULL,
    deletedAt TIMESTAMP,
    active BOOLEAN NOT NULL DEFAULT true,
    registeredAt TIMESTAMP
);
```

## 💡 Code Examples

### Synchronous Operations

```python
from generated.db import sync, models
from generated.db.models import EmailConfigType

# Initialize database connection
db = sync.Querier("postgresql://user:pass@localhost:5432/db")

# Create email config
config = db.create_email_config(models.CreateEmailConfigParams(
    uuid="unique-uuid",
    type=EmailConfigType.TRANSACTIONAL,
    agency_id="agency-001",
    provider_id="provider-001",
    # ... other fields
))

# Get config by UUID
config = db.get_email_config_by_uuid("unique-uuid")

# Update config
updated = db.update_email_config(models.UpdateEmailConfigParams(
    uuid="unique-uuid",
    type=EmailConfigType.CAMPAIGN,
    # ... other fields
))
```

### Asynchronous Operations

```python
from generated.db import async_queries, models

# Initialize async database connection
db = await async_queries.Querier("postgresql://user:pass@localhost:5432/db")

# Create config asynchronously
config = await db.create_email_config(params)

# Concurrent operations
tasks = [
    db.get_email_config_by_uuid(uuid1),
    db.get_email_config_by_uuid(uuid2),
    db.get_email_config_by_uuid(uuid3)
]
results = await asyncio.gather(*tasks)
```

## 🔍 Generated Code Features

### Type Safety
- All database operations are fully typed
- Pydantic models for input/output validation
- Enum support for `EmailConfigType`

### Query Methods
- `create_email_config()` - Create new email config
- `get_email_config_by_uuid()` - Get config by UUID
- `get_email_configs_by_agency()` - Get configs by agency
- `get_email_configs_by_type()` - Get configs by type
- `update_email_config()` - Update existing config
- `soft_delete_email_config()` - Soft delete config
- `activate_email_config()` / `deactivate_email_config()` - Toggle active status
- `list_active_email_configs()` - List all active configs
- `get_email_configs_by_domain_and_type()` - Complex query with multiple filters

### Error Handling
- Proper exception handling for database errors
- Type-safe error responses
- Graceful handling of missing records

## 🧪 Testing

The demo includes comprehensive examples of:
- ✅ Basic CRUD operations
- ✅ Concurrent async operations
- ✅ Error handling scenarios
- ✅ Type validation
- ✅ Database constraints

## 🚨 Common Issues

### "Generated code not found"
```bash
# Run sqlc generate first
sqlc generate
```

### Database connection errors
```bash
# Check your DATABASE_URL
echo $DATABASE_URL

# Ensure PostgreSQL is running
brew services start postgresql  # macOS
sudo systemctl start postgresql # Linux
```

### Missing dependencies
```bash
# Install all requirements
pip install -r requirements.txt
```

## 📚 Additional Resources

- [sqlc Documentation](https://docs.sqlc.dev/)
- [sqlc-gen-python GitHub](https://github.com/sqlc-dev/sqlc-gen-python)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Pydantic Documentation](https://pydantic-docs.helpmanual.io/)

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📄 License

This project is open source and available under the [MIT License](LICENSE).
