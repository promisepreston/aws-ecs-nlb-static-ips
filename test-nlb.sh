#!/bin/bash

# Text formatting
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Set variables (update these with your deployment's values)
NLB_IP_1="10.0.1.10"
NLB_IP_2="10.0.2.10"
NLB_DNS_NAME="test-nlb-631ddf92a3ec7a87.elb.us-west-2.amazonaws.com"

echo -e "${YELLOW}NLB Static IP Test${NC}"
echo "Testing connectivity to the NLB static IPs and DNS name"
echo ""

# Test connectivity using netcat
echo -e "${YELLOW}Testing NLB Static IP 1 ($NLB_IP_1)...${NC}"
nc -z -v -w5 $NLB_IP_1 80
echo ""

echo -e "${YELLOW}Testing NLB Static IP 2 ($NLB_IP_2)...${NC}"
nc -z -v -w5 $NLB_IP_2 80
echo ""

echo -e "${YELLOW}Testing NLB DNS name ($NLB_DNS_NAME)...${NC}"
nc -z -v -w5 $NLB_DNS_NAME 80
echo ""

# Try HTTP connections
echo -e "${YELLOW}Testing HTTP request to NLB Static IP 1...${NC}"
curl -v http://$NLB_IP_1
echo ""

echo -e "${YELLOW}Testing HTTP request to NLB Static IP 2...${NC}"
curl -v http://$NLB_IP_2
echo ""

echo -e "${YELLOW}Testing HTTP request to NLB DNS name...${NC}"
curl -v http://$NLB_DNS_NAME
echo ""

echo -e "${YELLOW}Test Complete${NC}"