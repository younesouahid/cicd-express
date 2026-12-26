#!/bin/bash

set -euo pipefail

TAG="$1"
IMAGE="ghcr.io/younesouahid/cicd-express:$TAG"
CONTAINER="cicd-express"

echo "Deploying image: $IMAGE"

# Pull the selected image
docker pull "$IMAGE"

# Remove the previous container if it exists
if docker container inspect "$CONTAINER" > /dev/null 2>&1; then
    docker rm -f "$CONTAINER"
fi

# Start the selected version
docker run -d \
    --name "$CONTAINER" \
    --restart unless-stopped \
    -p 3000:3000 \
    "$IMAGE"

# Verify HTTP health
for i in {1..15}; do
    HTTP_STATUS=$(curl -s -o /dev/null \
        -w "%{http_code}" \
        --max-time 3 \
        http://localhost:3000/api/health || true)

    if [ "$HTTP_STATUS" = "200" ]; then
        break
    fi

    sleep 2
done

if [ "$HTTP_STATUS" != "200" ]; then
    echo "Health check failed"
    exit 1
fi

echo "Health check successful: HTTP $HTTP_STATUS"

# Verify the deployed version
VERSION_JSON=$(curl -fsS --max-time 5 \
    http://localhost:3000/api/version)

echo "Running version: $VERSION_JSON"

RUNNING_VERSION=$(printf '%s' "$VERSION_JSON" | \
    python3 -c 'import json,sys; print(json.load(sys.stdin)["version"])')

if [ "$RUNNING_VERSION" != "$TAG" ]; then
    echo "Version verification failed"
    exit 1
fi

echo "Deployment successful: $TAG"