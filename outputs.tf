# Output values for AWS EC2 Terraform configuration

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.web_server.id
}

output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_eip.web_server_eip.public_ip
}

output "instance_private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = aws_instance.web_server.private_ip
}

output "instance_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_eip.web_server_eip.public_dns
}

output "security_group_id" {
  description = "ID of the security group"
  value       = aws_security_group.web_sg.id
}

output "key_pair_name" {
  description = "Name of the key pair"
  value       = aws_key_pair.example_key.key_name
}

output "web_url" {
  description = "URL to access the web server"
  value       = "http://${aws_eip.web_server_eip.public_ip}"
}

output "ssh_command" {
  description = "Command to SSH into the instance"
  value       = "ssh -i ~/.ssh/terraform-example-key ec2-user@${aws_eip.web_server_eip.public_ip}"
}