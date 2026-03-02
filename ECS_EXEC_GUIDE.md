# ECS Exec Access Guide

This guide explains how to access your ECS containers using ECS Exec (AWS Systems Manager Session Manager).

## Prerequisites

1. **AWS CLI** - Version 2.x or later
2. **Session Manager Plugin** - Required for ECS Exec

### Install Session Manager Plugin

**macOS:**
```bash
# Using Homebrew
brew install --cask session-manager-plugin

# Or download from AWS
curl "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/mac/sessionmanager-bundle.zip" -o "sessionmanager-bundle.zip"
unzip sessionmanager-bundle.zip
sudo ./sessionmanager-bundle/install -i /usr/local/sessionmanagerplugin -b /usr/local/bin/session-manager-plugin
```

**Linux:**
```bash
curl "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/linux_64bit/session-manager-plugin.rpm" -o "session-manager-plugin.rpm"
sudo yum install -y session-manager-plugin.rpm
```

**Verify installation:**
```bash
session-manager-plugin
```

## Accessing a Container

### Step 1: List Running Tasks

```bash
aws ecs list-tasks \
  --cluster tme-turn-detection-cluster \
  --service-name tme-turn-detection-cluster-service \
  --desired-status RUNNING
```

This returns task ARNs like:
```
arn:aws:ecs:us-east-1:123456789:task/tme-turn-detection-cluster/abc123def456
```

### Step 2: Connect to Container

Use the full task ARN or just the task ID (the part after the last `/`):

```bash
aws ecs execute-command \
  --cluster tme-turn-detection-cluster \
  --task abc123def456 \
  --container app \
  --interactive \
  --command "/bin/bash"
```

Or use `/bin/sh` if bash is not available:
```bash
aws ecs execute-command \
  --cluster tme-turn-detection-cluster \
  --task abc123def456 \
  --container app \
  --interactive \
  --command "/bin/sh"
```

### Step 3: Run Commands

Once connected, you can run any commands inside the container:
```bash
# Check processes
ps aux

# Check environment variables
env

# View logs
tail -f /var/log/app.log

# Debug networking
netstat -tulpn
curl localhost:5554

# Exit
exit
```

## Troubleshooting

### Error: "enable-execute-command is not enabled"

If you get this error after deploying:
1. Make sure `enable_execute_command = true` in your `terraform.tfvars`
2. Run `terraform apply` to update the service
3. Restart tasks for the change to take effect:
   ```bash
   aws ecs update-service \
     --cluster tme-turn-detection-cluster \
     --service tme-turn-detection-cluster-service \
     --force-new-deployment
   ```

### Error: "Session Manager plugin not found"

Install the Session Manager plugin (see Prerequisites above).

### Error: "Unable to start session"

Check that:
1. Your IAM user/role has permissions to use `ecs:ExecuteCommand`
2. The task has the correct IAM role with SSM permissions
3. The task is in RUNNING state

### Container doesn't have bash/sh

Some minimal containers (like distroless images) don't include shells. Try:
```bash
# For debugging such containers, you might need to:
# 1. Add a debug sidecar container with tools
# 2. Use a different base image
# 3. Access logs via CloudWatch instead
```

## One-Liner Scripts

### Quick connect to latest task
```bash
TASK=$(aws ecs list-tasks --cluster tme-turn-detection-cluster --service-name tme-turn-detection-cluster-service --query 'taskArns[0]' --output text | cut -d'/' -f3)
aws ecs execute-command --cluster tme-turn-detection-cluster --task $TASK --container app --interactive --command "/bin/bash"
```

### View all running tasks
```bash
aws ecs describe-tasks \
  --cluster tme-turn-detection-cluster \
  --tasks $(aws ecs list-tasks --cluster tme-turn-detection-cluster --service-name tme-turn-detection-cluster-service --query 'taskArns' --output text) \
  --query 'tasks[*].[taskArn,lastStatus,containers[0].name]' \
  --output table
```

## Security Notes

- ECS Exec sessions are logged to CloudWatch Logs
- Sessions are encrypted using AWS KMS
- Access is controlled via IAM policies
- Sessions automatically timeout after period of inactivity

## Disable ECS Exec

If you want to disable ECS Exec for security reasons:

1. Set `enable_execute_command = false` in `terraform.tfvars`
2. Run `terraform apply`
3. Force new deployment:
   ```bash
   aws ecs update-service \
     --cluster tme-turn-detection-cluster \
     --service tme-turn-detection-cluster-service \
     --force-new-deployment
   ```
