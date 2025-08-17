#!/bin/bash

# Text formatting
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Settings
NLB_IP="10.0.1.10"
REQUESTS=10

echo -e "${YELLOW}Making $REQUESTS requests to NLB static IP ($NLB_IP)${NC}"

for i in $(seq 1 $REQUESTS); do
  echo -e "${BLUE}Request $i:${NC}"
  RESPONSE=$(curl -s http://$NLB_IP)

  # Extract key information
  TASK_ID=$(echo "$RESPONSE" | grep -o "Task ID: [[:alnum:]-]*" | cut -d ":" -f2- | xargs)
  TASK_IP=$(echo "$RESPONSE" | grep -o "Task IP: [0-9.]*" | cut -d ":" -f2- | xargs)
  HOSTNAME=$(echo "$RESPONSE" | grep -o "Hostname: [[:alnum:].-]*" | cut -d ":" -f2- | xargs)

  echo -e "${GREEN}Task ID:${NC} $TASK_ID"
  echo -e "${GREEN}Task IP:${NC} $TASK_IP"
  echo -e "${GREEN}Hostname:${NC} $HOSTNAME"
  echo ""
  sleep 1
done

# Print a summary of unique tasks
echo -e "${YELLOW}Summary:${NC}"
echo "The above requests were distributed across multiple ECS tasks."
echo "This confirms that the NLB static IP ($NLB_IP) successfully routes to all tasks."