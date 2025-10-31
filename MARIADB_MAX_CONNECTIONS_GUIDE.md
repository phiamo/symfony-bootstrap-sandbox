# MariaDB Max User Connections Configuration Guide

## Problem
The MariaDB operator is limiting max_user_connections to 20, and you need more connections.

## Solution Options

### Option 1: MariaDB Operator (mariadb.org) - Using ConfigMap

For the official MariaDB Operator, you configure `max_user_connections` through a ConfigMap that contains MariaDB configuration.

#### Step 1: Create or Update ConfigMap

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: mariadb-config
  namespace: <your-namespace>
data:
  my.cnf: |
    [mysqld]
    max_user_connections = 100  # Set your desired value here
    max_connections = 200        # Also consider total max_connections
```

#### Step 2: Reference ConfigMap in MariaDB CRD

```yaml
apiVersion: mariadb.mmontes.io/v1alpha1
kind: MariaDB
metadata:
  name: mariadb-instance
  namespace: <your-namespace>
spec:
  # ... other configuration ...
  myCnfConfigMapKeyRef:
    name: mariadb-config
    key: my.cnf
  # ... rest of spec ...
```

### Option 2: Direct Configuration in MariaDB CRD

Some operators allow direct configuration in the CRD spec:

```yaml
apiVersion: mariadb.mmontes.io/v1alpha1
kind: MariaDB
metadata:
  name: mariadb-instance
  namespace: <your-namespace>
spec:
  # ... other configuration ...
  configMap:
    name: mariadb-config
  # OR directly:
  configuration:
    max_user_connections: "100"
```

### Option 3: Using SQL Command (Temporary)

You can also set it temporarily via SQL (will reset on restart):

```sql
SET GLOBAL max_user_connections = 100;
```

To make it permanent, use Option 1 or 2.

## Important Notes

1. **max_user_connections vs max_connections**:
   - `max_connections`: Total connections allowed to the server
   - `max_user_connections`: Maximum connections per user account
   - Ensure `max_connections` is >= total of all `max_user_connections` values

2. **After Configuration**:
   - Restart the MariaDB pod for changes to take effect
   - Verify with: `SHOW VARIABLES LIKE 'max_user_connections';`

3. **Resource Considerations**:
   - More connections = more memory usage
   - Monitor CPU and memory after increasing

## Verification

```sql
-- Check current setting
SHOW VARIABLES LIKE 'max_user_connections';

-- Check active connections per user
SELECT user, host, count(*) as connections 
FROM information_schema.processlist 
GROUP BY user, host;
```
