#!/usr/bin/env python3
"""
Test actual database write operations using sqlc-generated code with SQLAlchemy
"""

import os
import sys
import uuid
import time
from datetime import datetime
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker

# Add generated directory to path
sys.path.append('generated')

# Import generated code
try:
    import email_configs
    print("✅ Successfully imported generated code")
except ImportError as e:
    print(f"❌ Import error: {e}")
    print("Please run 'sqlc generate' first")
    exit(1)

def test_sqlalchemy_database_write():
    """Test actual database write operations using SQLAlchemy"""
    
    # Get database URL from environment
    db_url = os.getenv("DATABASE_URL")
    if not db_url:
        print("❌ DATABASE_URL environment variable not set")
        print("   Please set it to your database connection string:")
        print("   export DATABASE_URL='postgresql://postgres:dbprod@localhost:5432/avtal_dev?sslmode=prefer'")
        exit(1)
    
    print("🚀 Testing SQLAlchemy Database Write Operations")
    print("=" * 60)
    print(f"Database: {db_url.split('@')[-1] if '@' in db_url else db_url}")
    
    # Create SQLAlchemy engine and session
    try:
        print("\n🔌 Connecting to database with SQLAlchemy...")
        engine = create_engine(db_url)
        Session = sessionmaker(bind=engine)
        session = Session()
        print("✅ SQLAlchemy connection established")
        
        # Test 1: Create a new email config
        print("\n1. Testing CREATE operation...")
        current_time = int(time.time() * 1000)
        test_uuid = str(uuid.uuid4())
        
        # Create parameters using the generated dataclass
        create_params = email_configs.CreateEmailConfigParams(
            uuid=test_uuid,
            type="TRANSACTIONAL",
            agency_id="yGk1Pwn2lnPinFlbBJJGK",
            provider_id="SVtteKUwBq5u0Y4c5s204",
            ip_pool_name="test-pool",
            from_email="test@example.com",
            from_domain="test.example.com",
            reply_to_email="test-reply@example.com",
            email_api_key="test_api_key_123",
            create_time_l=current_time,
            update_time_l=current_time,
            registered_at=datetime.now()
        )
        
        print(f"✅ Created parameters object:")
        print(f"   UUID: {create_params.uuid}")
        print(f"   Type: {create_params.type}")
        print(f"   Agency: {create_params.agency_id}")
        print(f"   Provider: {create_params.provider_id}")
        
        # Execute the CREATE query using SQLAlchemy
        print(f"\n📝 Executing CREATE query with SQLAlchemy...")
        create_stmt = text(email_configs.CREATE_EMAIL_CONFIG)
        result = session.execute(create_stmt, {
            "p1": create_params.uuid,
            "p2": create_params.type,
            "p3": create_params.agency_id,
            "p4": create_params.provider_id,
            "p5": create_params.ip_pool_name,
            "p6": create_params.from_email,
            "p7": create_params.from_domain,
            "p8": create_params.reply_to_email,
            "p9": create_params.email_api_key,
            "p10": create_params.create_time_l,
            "p11": create_params.update_time_l,
            "p12": create_params.registered_at
        })
        
        # Get the created record
        created_record = result.fetchone()
        print(f"✅ Successfully created email config!")
        print(f"   ID: {created_record.id}")
        print(f"   UUID: {created_record.uuid}")
        print(f"   Type: {created_record.type}")
        print(f"   Agency: {created_record.agencyId}")
        print(f"   Provider: {created_record.providerId}")
        print(f"   Active: {created_record.active}")
        
        # Test 2: Read the created record
        print(f"\n2. Testing READ operation...")
        get_stmt = text(email_configs.GET_EMAIL_CONFIG_BY_UUID)
        result = session.execute(get_stmt, {"p1": test_uuid})
        read_record = result.fetchone()
        
        if read_record:
            print(f"✅ Successfully retrieved email config!")
            print(f"   ID: {read_record.id}")
            print(f"   UUID: {read_record.uuid}")
            print(f"   Type: {read_record.type}")
            print(f"   From Email: {read_record.fromEmail}")
            print(f"   From Domain: {read_record.fromDomain}")
        else:
            print(f"❌ Failed to retrieve created record")
        
        # Test 3: Update the record
        print(f"\n3. Testing UPDATE operation...")
        update_time = int(time.time() * 1000)
        update_stmt = text(email_configs.UPDATE_EMAIL_CONFIG)
        
        result = session.execute(update_stmt, {
            "p1": "CAMPAIGN",  # type
            "p2": "updated-pool",  # ip_pool_name
            "p3": "updated@example.com",  # from_email
            "p4": "updated.example.com",  # from_domain
            "p5": "updated-reply@example.com",  # reply_to_email
            "p6": "updated_api_key_456",  # email_api_key
            "p7": update_time,  # update_time_l
            "p8": datetime.now(),  # registered_at
            "p9": test_uuid  # uuid (for WHERE clause)
        })
        
        updated_record = result.fetchone()
        print(f"✅ Successfully updated email config!")
        print(f"   New Type: {updated_record.type}")
        print(f"   New From Email: {updated_record.fromEmail}")
        print(f"   New From Domain: {updated_record.fromDomain}")
        
        # Test 4: List active records
        print(f"\n4. Testing LIST operation...")
        list_stmt = text(email_configs.LIST_ACTIVE_EMAIL_CONFIGS)
        result = session.execute(list_stmt)
        active_records = result.fetchall()
        print(f"✅ Found {len(active_records)} active email configs")
        
        # Test 5: Soft delete the test record
        print(f"\n5. Testing SOFT DELETE operation...")
        delete_stmt = text(email_configs.SOFT_DELETE_EMAIL_CONFIG)
        result = session.execute(delete_stmt, {
            "p1": update_time,  # update_time_l
            "p2": test_uuid  # uuid
        })
        
        deleted_record = result.fetchone()
        print(f"✅ Successfully soft deleted email config!")
        print(f"   Deleted At: {deleted_record.deletedAt}")
        print(f"   Active: {deleted_record.active}")
        
        # Verify it's no longer in active list
        result = session.execute(list_stmt)
        active_records_after_delete = result.fetchall()
        print(f"✅ Active records after delete: {len(active_records_after_delete)}")
        
        # Commit the transaction
        session.commit()
        print(f"\n✅ All operations completed successfully!")
        print(f"✅ Transaction committed to database")
        
    except Exception as e:
        print(f"❌ Error: {e}")
        if 'session' in locals():
            session.rollback()
            print(f"✅ Transaction rolled back")
    finally:
        if 'session' in locals():
            session.close()
            print(f"✅ SQLAlchemy session closed")

def main():
    """Main test function"""
    print("Testing SQLAlchemy database write operations with sqlc-gen-python")
    print("This will perform real CRUD operations on your database")
    print()
    
    # Confirm before proceeding
    response = input("⚠️  This will create test data in your database. Continue? (y/N): ")
    if response.lower() != 'y':
        print("❌ Operation cancelled")
        return
    
    test_sqlalchemy_database_write()

if __name__ == "__main__":
    main()
