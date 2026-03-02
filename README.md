# ECS Cluster Terraform Configuration

This Terraform configuration creates an AWS ECS Fargate cluster with a task definition and service to run your Docker containers.

## What's Created

- **ECS Cluster** with Fargate and Fargate Spot capacity providers
- **ECS Task Definition** to specify your Docker image and configuration
- **ECS Service** to run and maintain your tasks
- **IAM Roles** for task execution and task permissions
- **Security Group** to control network access to your tasks
- **CloudWatch Log Group** for container logs

## Prerequisites

1. AWS CLI configured with appropriate credentials
2. Terraform installed (>= 1.0)
3. A VPC with subnets (public or private with NAT gateway)
4. Your Docker image available (in ECR or public registry)

## Quick Start

### 1. Configure Variables

Copy the example variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and set your values:

```hcl
# Required
vpc_id     = "vpc-xxxxxxxxxxxxx"
subnet_ids = ["subnet-xxxxx", "subnet-yyyy"]

# Your Docker image
docker_image = "123456789.dkr.ecr.us-east-1.amazonaws.com/my-app:latest"

# Optional customization
cluster_name   = "my-app-cluster"
container_port = 8080
task_cpu       = "512"
task_memory    = "1024"
desired_count  = 2
```

### 2. Initialize and Apply

```bash
# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Create resources
terraform apply
```

### 3. Access Your Service

After deployment, your tasks will be running. You can:

```bash
# View cluster status
aws ecs describe-clusters --clusters $(terraform output -raw cluster_name)

# List running tasks
aws ecs list-tasks --cluster $(terraform output -raw cluster_name)

# View logs
aws logs tail $(terraform output -raw cloudwatch_log_group) --follow
```

## Configuration Options

### Docker Image Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `docker_image` | Docker image URL | `nginx:latest` |
| `container_name` | Container name | `app` |
| `container_port` | Port exposed by container | `80` |
| `environment_variables` | Environment variables map | `{}` |

### Task Resources

Valid CPU/Memory combinations (Fargate):

| CPU | Memory Options |
|-----|----------------|
| 256 | 512MB, 1GB, 2GB |
| 512 | 1GB - 4GB (1GB increments) |
| 1024 | 2GB - 8GB (1GB increments) |
| 2048 | 4GB - 16GB (1GB increments) |
| 4096 | 8GB - 30GB (1GB increments) |

### Network Configuration

- `vpc_id` - **(Required)** Your VPC ID
- `subnet_ids` - **(Required)** List of subnet IDs where tasks will run
- `assign_public_ip` - Set to `true` if using public subnets, `false` for private with NAT
- `allowed_cidr_blocks` - CIDR blocks allowed to connect to container port

## Using with ECR

If your image is in Amazon ECR:

1. Your task execution role already has permissions to pull from ECR
2. Set `docker_image` to your ECR URL:
   ```hcl
   docker_image = "123456789.dkr.ecr.us-east-1.amazonaws.com/my-app:latest"
   ```

## Environment Variables

Pass environment variables to your container:

```hcl
environment_variables = {
  APP_ENV      = "production"
  DATABASE_URL = "postgresql://..."
  API_KEY      = "your-api-key"
}
```

**Note:** For sensitive values, consider using AWS Secrets Manager instead.

## Viewing Logs

Container logs are automatically sent to CloudWatch Logs:

```bash
# View logs
aws logs tail /ecs/my-ecs-cluster/app --follow

# Or using output
aws logs tail $(terraform output -raw cloudwatch_log_group) --follow
```

## Scaling

To change the number of running tasks:

```hcl
desired_count = 3  # Run 3 tasks
```

Then apply:
```bash
terraform apply
```

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

## Outputs

After applying, these outputs are available:

- `cluster_id` - ECS cluster ID
- `cluster_arn` - ECS cluster ARN
- `task_definition_arn` - Task definition ARN
- `service_name` - ECS service name
- `security_group_id` - Security group ID
- `cloudwatch_log_group` - CloudWatch log group name

Access outputs with:
```bash
terraform output
terraform output -raw cluster_name
```
