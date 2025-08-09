# AWS EC2 Instance with Terraform

This example demonstrates how to create an EC2 instance in AWS using Terraform.

## What This Creates

- **EC2 Instance**: Amazon Linux 2 with Apache web server
- **Security Group**: Allows SSH (22), HTTP (80), and HTTPS (443)
- **Elastic IP**: Static public IP address
- **Key Pair**: SSH access to the instance

## Prerequisites

1. **AWS Account**: You need an AWS account with appropriate permissions
2. **AWS CLI**: Configure with `aws configure`
3. **Terraform**: Install from [terraform.io](https://www.terraform.io/downloads.html)
4. **SSH Key Pair**: Generate with `ssh-keygen -t ed25519 -C "your_email@example.com"`

## Setup Steps

### 1. Configure AWS Credentials
```bash
aws configure
# Enter your Access Key ID, Secret Access Key, Default Region, and Output Format
```

### 2. Generate SSH Key Pair (if you don't have one)
```bash
ssh-keygen -t ed25519 -C "your_email@example.com"
# Press Enter to accept default location (~/.ssh/id_ed25519)
# Enter a passphrase (optional but recommended)
```

### 3. Copy Your Public Key
```bash
cat ~/.ssh/id_ed25519.pub
# Copy the output - you'll need this for terraform.tfvars
```

### 4. Configure Terraform Variables
```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and add your public key
```

### 5. Deploy the Infrastructure

```bash
# Initialize Terraform (downloads AWS provider)
terraform init

# Review what will be created
terraform plan

# Create the resources
terraform apply
# Type 'yes' when prompted
```

### 6. Access Your Instance

After deployment, Terraform will show outputs including:
- Public IP address
- SSH command to connect
- Web URL to view the test page

```bash
# SSH into your instance
ssh -i ~/.ssh/id_ed25519 ec2-user@<PUBLIC_IP>

# View the web page
curl http://<PUBLIC_IP>
# Or open http://<PUBLIC_IP> in your browser
```

### 7. Clean Up

```bash
# Destroy all resources to avoid charges
terraform destroy
# Type 'yes' when prompted
```

## File Structure

```
terraform-test/
├── main.tf                 # Main Terraform configuration
├── variables.tf            # Variable definitions
├── outputs.tf              # Output definitions
├── terraform.tfvars.example # Example variables file
├── terraform.tfvars        # Your variables (not in git)
├── terraform.tfstate       # State file (managed by Terraform)
└── README.md              # This file
```

## Key Learning Points

### 1. **Resources vs Data Sources**
- `resource`: Creates/manages AWS resources
- `data`: Queries existing AWS resources

### 2. **Dependencies**
- Terraform automatically determines resource creation order
- Use `depends_on` for explicit dependencies

### 3. **Variables**
- Define in `variables.tf`
- Set values in `terraform.tfvars`
- Include validation rules for safety

### 4. **Outputs**
- Display important information after deployment
- Can be used by other Terraform configurations

### 5. **State Management**
- Terraform tracks resource state in `terraform.tfstate`
- Never edit this file manually
- Consider remote state for production

## Security Best Practices

1. **Restrict SSH Access**: Replace `0.0.0.0/0` with your IP address
2. **Use Strong SSH Keys**: ed25519 keys are recommended
3. **Enable Encryption**: Root volume encryption is enabled by default
4. **Regular Updates**: Keep AMIs and packages updated
5. **Least Privilege**: Use IAM roles with minimal required permissions

## Cost Considerations

- **t3.micro**: ~$8.50/month (if running 24/7)
- **Elastic IP**: Free while attached to running instance
- **EBS Volume**: ~$0.80/month for 8GB gp3

**Remember**: Always run `terraform destroy` when done testing to avoid charges!

## Troubleshooting

### Common Issues

1. **"InvalidKeyPair.NotFound"**: Your public key isn't set in terraform.tfvars
2. **"UnauthorizedOperation"**: Your AWS credentials lack permissions  
3. **"InvalidAMIID.NotFound"**: AMI not available in your region
4. **SSH Connection Refused**: Security group or key pair misconfiguration

### Useful Commands

```bash
# See current state
terraform show

# List resources
terraform state list

# Get specific output
terraform output instance_public_ip

# Format code
terraform fmt

# Validate configuration  
terraform validate
```