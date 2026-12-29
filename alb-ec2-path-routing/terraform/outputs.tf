output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = aws_lb.application.dns_name
}

output "alb_url" {
  description = "HTTP endpoint of the Application Load Balancer."
  value       = "http://${aws_lb.application.dns_name}"
}

output "error_route_url" {
  description = "URL demonstrating the ALB fixed-response 404 listener rule."
  value       = "http://${aws_lb.application.dns_name}/error"
}

output "availability_zones_used" {
  description = "All Availability Zones in the target European region attached to the ALB."
  value       = data.aws_availability_zones.available.names
}

output "instance_ids" {
  description = "IDs of the keyless EC2 backend instances."
  value       = aws_instance.web[*].id
}

output "instance_private_ips" {
  description = "Private IPv4 addresses of the EC2 backend instances."
  value       = aws_instance.web[*].private_ip
}

output "instance_public_ips" {
  description = "Public IPv4 addresses of the EC2 backend instances (direct inbound access is blocked by SG)."
  value       = aws_instance.web[*].public_ip
}

output "ssm_session_commands" {
  description = "AWS CLI commands to open keyless SSM Session Manager shells on the EC2 instances."
  value       = [for id in aws_instance.web[*].id : "aws ssm start-session --target ${id} --region ${var.aws_region}"]
}
