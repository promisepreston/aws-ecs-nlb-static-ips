# ECS with NLB Static IPs

This project demonstrates how to provision an AWS ECS Fargate service fronted by an internal Network Load Balancer (NLB) that uses static private IP addresses. The entire infrastructure is defined using Terraform.

## Prerequisites

- An AWS account
- Terraform v1.4.6 or later
- AWS CLI configured with appropriate credentials
- An existing SSH key pair in your AWS account

## Architecture Overview

The Terraform configuration creates the following resources:

### Core Infrastructure

- **VPC**: A custom VPC with public and private subnets across two Availability Zones
- **Networking**: An Internet Gateway for public subnets and NAT Gateways for private subnets to allow outbound traffic

### Container Platform

- **ECS Cluster**: A Fargate-based ECS cluster to host the application
- **ECS Service**: An NGINX service running two tasks, configured to be behind the NLB

### Load Balancing

- **Network Load Balancer (NLB)**: An internal NLB with two static private IPs, one in each private subnet, to provide a stable endpoint for the ECS service

### Testing Infrastructure

- **External Client Instance**: An EC2 instance in a public subnet to act as a bastion host
- **Test Instance**: An EC2 instance in a private subnet to run connectivity tests against the NLB's static IPs

## Deployment

### 1. Configure Variables

Update the `terraform.tfvars` file with your specific settings. At a minimum, you should review the `aws_region` and `ssh_key_name`.

```hcl
aws_region           = "us-west-2"
environment          = "test"
ssh_key_name         = "your-ssh-key-name"
# ... other variables
```

### 2. Initialize Terraform

Download the necessary provider plugins:

```bash
terraform init
```

### 3. Plan the Deployment

Review the resources that will be created:

```bash
terraform plan
```

### 4. Apply the Configuration

Provision the AWS resources:

```bash
terraform apply
```

## Validation

After the deployment is complete, use the provided scripts to test the setup.

### 1. Connect to the Test Instance

SSH into the "external_client" instance using its public IP, which is available in the Terraform output. From there, SSH into the private "test" instance.

```bash
# Get the public IP of the external client
EXTERNAL_CLIENT_IP=$(terraform output -raw external_client_public_ip)
ssh -i /path/to/your/key.pem ec2-user@$EXTERNAL_CLIENT_IP

# From the external client, connect to the private test instance
ssh -i /path/to/your/key.pem ec2-user@<private_ip_of_test_instance>
```

### 2. Run Test Scripts

The repository contains several scripts to validate the NLB and ECS service:

- **`test-nlb.sh`**: Checks basic TCP connectivity to the NLB's static IPs and DNS name
- **`identify-tasks.sh`**: Sends multiple requests to the NLB to show that traffic is being distributed across different ECS tasks
- **`scaling-test.sh`**: Scales the ECS service up and down to demonstrate that the NLB static IPs remain stable and continue to route traffic correctly during scaling events

Upload these scripts to the test instance and execute them:

```bash
chmod +x test-nlb.sh
./test-nlb.sh
```

## Cleanup

To remove all the resources created by this project:

```bash
terraform destroy
```

## Key Features

- **Static IP Addresses**: The NLB maintains consistent private IP addresses across service scaling events
- **High Availability**: Resources are distributed across multiple Availability Zones
- **Internal Load Balancing**: The NLB is internal-facing, providing secure access within the VPC
- **Automated Testing**: Included scripts validate connectivity and load distribution
- **Infrastructure as Code**: Complete infrastructure definition using Terraform

## Troubleshooting

If you encounter issues during deployment or testing:

1. Verify your AWS credentials are properly configured
2. Ensure the specified SSH key exists in your AWS account
3. Check that your AWS account has sufficient permissions for ECS, VPC, and EC2 operations
4. Review Terraform logs for specific error messages during `terraform apply`

## Security Considerations

- The NLB is configured as internal-only for security
- EC2 instances use SSH key authentication
- Private subnets prevent direct internet access to application instances
- NAT Gateways provide controlled outbound internet access for private resources
