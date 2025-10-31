#!/bin/bash

# Script to check MariaDB operator configuration and max_user_connections

NAMESPACE="${1:-default}"

echo "=== MariaDB Operator Configuration Checker ==="
echo "Namespace: $NAMESPACE"
echo ""

# Check for MariaDB CRDs
echo "1. Checking for MariaDB CRDs..."
kubectl get crd 2>/dev/null | grep -i mariadb || echo "   No MariaDB CRDs found"

# Check for MariaDB instances
echo ""
echo "2. Checking for MariaDB instances..."
kubectl get mariadb -n "$NAMESPACE" 2>/dev/null || \
kubectl get mariadbs -n "$NAMESPACE" 2>/dev/null || \
echo "   No MariaDB instances found (or CRD name is different)"

# Check for ConfigMaps
echo ""
echo "3. Checking for MariaDB ConfigMaps..."
kubectl get configmap -n "$NAMESPACE" 2>/dev/null | grep -i mariadb || \
echo "   No MariaDB ConfigMaps found"

# Check for MariaDB pods
echo ""
echo "4. Checking for MariaDB pods..."
PODS=$(kubectl get pods -n "$NAMESPACE" 2>/dev/null | grep -i mariadb | awk '{print $1}')
if [ -z "$PODS" ]; then
    echo "   No MariaDB pods found"
else
    echo "   Found pods:"
    echo "$PODS" | while read pod; do
        echo "   - $pod"
    done
    
    # Try to get current max_user_connections from first pod
    FIRST_POD=$(echo "$PODS" | head -1)
    if [ -n "$FIRST_POD" ]; then
        echo ""
        echo "5. Current max_user_connections setting:"
        kubectl exec -n "$NAMESPACE" "$FIRST_POD" -- mysql -e "SHOW VARIABLES LIKE 'max_user_connections';" 2>/dev/null || \
        echo "   Could not connect to pod (may need credentials)"
    fi
fi

echo ""
echo "=== Check Complete ==="
echo ""
echo "Next steps:"
echo "1. Review MARIADB_MAX_CONNECTIONS_GUIDE.md for configuration options"
echo "2. Update mariadb-configmap.yaml with your namespace and desired value"
echo "3. Follow APPLY_INSTRUCTIONS.md to apply changes"
