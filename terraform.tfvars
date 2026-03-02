# AWS Configuration
aws_region   = "us-east-1"
cluster_name = "tme-turn-detection-cluster"

# Docker Configuration
docker_image     =  "018537234677.dkr.ecr.us-east-1.amazonaws.com/github.com/twilio-internal/tme-turn-detection:20260129T150512-VMEDIA-4690-g2914a879"
container_name   = "tme-turn-detection"
container_port   = 5554
task_cpu         = "256"   # Valid values: 256, 512, 1024, 2048, 4096
task_memory      = "512"   # Valid values depend on CPU (see AWS docs)
desired_count    = 0

# Environment Variables (optional)
environment_variables = {
  # ENV_VAR_NAME = "value"
  # ANOTHER_VAR  = "another_value"
}

# Network Configuration (REQUIRED)
vpc_id     = "vpc-74292b0e"
subnet_ids = ["subnet-d74cbf88", "subnet-271aec41", "subnet-84ed11a5", "subnet-3c38be71", "subnet-6c070252", "subnet-4d41e943"] 
assign_public_ip = true  # Set to true if using public subnets, false if using private subnets with NAT

# Security
allowed_cidr_blocks = ["0.0.0.0/0"]  # Restrict this for production!

# Tags (optional)
tags = {
  Environment = "dev"
  ManagedBy   = "terraform"
}
