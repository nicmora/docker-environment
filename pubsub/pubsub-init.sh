#!/bin/bash

set -e

PROJECT_ID="local-pubsub"
BASE_URL="http://localhost:8085"

# Start the PubSub emulator in the background
gcloud beta emulators pubsub start --host-port=0.0.0.0:8085 --project="${PROJECT_ID}" &
EMULATOR_PID=$!

# Wait for emulator to be ready
echo "Waiting for PubSub emulator to start..."
until curl -s -o /dev/null "${BASE_URL}"; do
  sleep 1
done
echo "PubSub emulator is ready!"

# Create topics
echo "Creating topics..."
curl -s -X PUT "${BASE_URL}/v1/projects/${PROJECT_ID}/topics/local-topic"
echo ""

# Create subscriptions
echo "Creating subscriptions..."

curl -s -X PUT "${BASE_URL}/v1/projects/${PROJECT_ID}/subscriptions/local-subscriber" \
  -H "Content-Type: application/json" \
  -d "{\"topic\": \"projects/${PROJECT_ID}/topics/local-topic\"}"
echo ""

echo "PubSub setup complete!"

# Keep container alive by waiting on the emulator process
wait $EMULATOR_PID
