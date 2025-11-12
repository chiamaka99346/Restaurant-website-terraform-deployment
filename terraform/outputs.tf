output "ec2_instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.restaurant_web.id
}

output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance (Elastic IP)"
  value       = aws_eip.restaurant_eip.public_ip
}

output "ec2_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_instance.restaurant_web.public_dns
}

output "security_group_id" {
  description = "ID of the security group"
  value       = aws_security_group.restaurant_sg.id
}

output "ssh_command" {
  description = "SSH command to connect to the EC2 instance"
  value       = "ssh -i ~/.ssh/chiamaka-key.pem ec2-user@${aws_eip.restaurant_eip.public_ip}"
}

output "route53_nameservers" {
  description = "Route53 nameservers (if using Route53)"
  value       = var.use_route53 ? aws_route53_zone.main[0].name_servers : []
}

output "domain_configuration" {
  description = "Domain configuration instructions"
  value       = var.use_route53 ? "Update your domain registrar to use the Route53 nameservers listed above" : "Create an A record pointing ${var.domain_name} to ${aws_eip.restaurant_eip.public_ip}"
}
