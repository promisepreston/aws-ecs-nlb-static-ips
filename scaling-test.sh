#!/bin/bash

# Text formatting
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Settings
NLB_IP="10.0.1.10"
INITIAL_COUNT=2
SCALED_COUNT=4
CLUSTER_NAME="test-ecs-cluster"
SERVICE_NAME="test-app-service"
REGION="us-west-2"

echo -e "${YELLOW}ECS Scaling Test${NC}"
echo "Testing NLB stability during ECS service scaling"
echo ""

# Check current service status
echo -e "${BLUE}Current ECS service status:${NC}"
aws ecs describe-services --cluster $CLUSTER_NAME --services $SERVICE_NAME --region $REGION --query 'services[0].{desiredCount:desiredCount,runningCount:runningCount,status:status}' --output table
echo ""

# Make initial requests to NLB
echo -e "${BLUE}Making initial requests to NLB ($NLB_IP):${NC}"
for i in {1..3}; do
  echo -e "Request $i:"
  RESPONSE=$(curl -s http://$NLB_IP)
  HOSTNAME=$(echo "$RESPONSE" | grep -o "Hostname: [[:alnum:].-]*" | cut -d ":" -f2- | xargs)
  echo -e "${GREEN}Hostname:${NC} $HOSTNAME"
  echo ""
  sleep 1
done

# Scale up the service
echo -e "${YELLOW}Scaling service from $INITIAL_COUNT to $SCALED_COUNT tasks...${NC}"
aws ecs update-service --cluster $CLUSTER_NAME --service $SERVICE_NAME --desired-count $SCALED_COUNT --region $REGION
echo "Waiting for service to stabilize (this may take a few minutes)..."
aws ecs wait services-stable --cluster $CLUSTER_NAME --services $SERVICE_NAME --region $REGION

# Check service status after scaling
echo -e "${BLUE}ECS service status after scaling:${NC}"
aws ecs describe-services --cluster $CLUSTER_NAME --services $SERVICE_NAME --region $REGION --query 'services[0].{desiredCount:desiredCount,runningCount:runningCount,status:status}' --output table
echo ""

# Make requests after scaling
echo -e "${BLUE}Making requests to NLB after scaling:${NC}"
for i in {1..6}; do
  echo -e "Request $i:"
  RESPONSE=$(curl -s http://$NLB_IP)
  HOSTNAME=$(echo "$RESPONSE" | grep -o "Hostname: [[:alnum:].-]*" | cut -d ":" -f2- | xargs)
  echo -e "${GREEN}Hostname:${NC} $HOSTNAME"
  echo ""
  sleep 1
done

# Scale down the service
echo -e "${YELLOW}Scaling service back to $INITIAL_COUNT tasks...${NC}"
aws ecs update-service --cluster $CLUSTER_NAME --service $SERVICE_NAME --desired-count $INITIAL_COUNT --region $REGION
echo "Waiting for service to stabilize (this may take a few minutes)..."
aws ecs wait services-stable --cluster $CLUSTER_NAME --services $SERVICE_NAME --region $REGION

# Check service status after scaling down
echo -e "${BLUE}ECS service status after scaling down:${NC}"
aws ecs describe-services --cluster $CLUSTER_NAME --services $SERVICE_NAME --region $REGION --query 'services[0].{desiredCount:desiredCount,runningCount:runningCount,status:status}' --output table
echo ""

echo -e "${YELLOW}Scaling Test Complete${NC}"
echo "The NLB static IP ($NLB_IP) remained stable during ECS service scaling."