# How to Apply the Configuration

## Prerequisites
- Kubernetes cluster with MariaDB operator installed
- kubectl configured to access your cluster
- Appropriate permissions to create/update ConfigMaps and MariaDB resources

## Steps

### 1. Identify Your MariaDB Instance

First, find your existing MariaDB instance:

```bash
kubectl get mariadb -A
# OR
kubectl get mariadbs -A
```

### 2. Check Current Configuration

Check if there's an existing ConfigMap:

```bash
kubectl get configmap -n <your-namespace> | grep mariadb
```

View the current MariaDB instance configuration:

```bash
kubectl get mariadb <instance-name> -n <your-namespace> -o yaml
```

### 3. Create/Update ConfigMap

#### If ConfigMap doesn't exist:
```bash
# Edit the namespace in mariadb-configmap.yaml first
kubectl apply -f mariadb-configmap.yaml
```

#### If ConfigMap exists:
```bash
# Edit it directly
kubectl edit configmap mariadb-config -n <your-namespace>
# Add or update the max_user_connections value in the my.cnf section
```

### 4. Update MariaDB Instance

#### Option A: If creating new instance
```bash
# Edit mariadb-instance-example.yaml with your values
kubectl apply -f mariadb-instance-example.yaml
```

#### Option B: If updating existing instance
```bash
# Edit the existing MariaDB resource
kubectl edit mariadb <instance-name> -n <your-namespace>
# Add or update the myCnfConfigMapKeyRef section to reference your ConfigMap
```

Example addition to spec:
```yaml
spec:
  # ... existing config ...
  myCnfConfigMapKeyRef:
    name: mariadb-config
    key: my.cnf
```

### 5. Restart MariaDB Pod

After updating the configuration, restart the MariaDB pod:

```bash
# Find the pod name
kubectl get pods -n <your-namespace> | grep mariadb

# Delete the pod (it will be recreated with new config)
kubectl delete pod <mariadb-pod-name> -n <your-namespace>
```

### 6. Verify Configuration

Connect to MariaDB and verify:

```bash
# Get pod name
POD=$(kubectl get pods -n <your-namespace> | grep mariadb | head -1 | awk '{print $1}')

# Connect to MariaDB
kubectl exec -it $POD -n <your-namespace> -- mysql -u root -p

# Run verification queries
SHOW VARIABLES LIKE 'max_user_connections';
SHOW VARIABLES LIKE 'max_connections';
```

## Troubleshooting

### If changes don't take effect:
1. Ensure ConfigMap is properly referenced in MariaDB CRD
2. Check pod logs: `kubectl logs <pod-name> -n <your-namespace>`
3. Verify ConfigMap content: `kubectl get configmap mariadb-config -n <your-namespace> -o yaml`
4. Ensure pod was restarted after ConfigMap update

### If operator doesn't support ConfigMap:
Some operators may use different configuration methods:
- Check operator documentation for configuration options
- Look for environment variables
- Check for custom configuration fields in the CRD spec

## Alternative: Quick SQL Fix (Temporary)

If you need an immediate fix without restarting:

```bash
POD=$(kubectl get pods -n <your-namespace> | grep mariadb | head -1 | awk '{print $1}')
kubectl exec -it $POD -n <your-namespace> -- mysql -u root -p -e "SET GLOBAL max_user_connections = 100;"
```

**Note:** This will reset on pod restart. Use ConfigMap method for permanent fix.
