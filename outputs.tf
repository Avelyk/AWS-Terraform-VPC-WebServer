output "vpc_id" {
  description = "ID of the custom VPC"
  value       = aws_vpc.portfolio_vpc.id
}

output "ec2_public_ip" {
  description = "Public IPv4 address of the Nginx EC2 instance"
  value       = aws_instance.web_server.public_ip
}

output "web_server_url" {
  description = "Live HTTP URL for the deployed Nginx page"
  value       = "http://${aws_instance.web_server.public_ip}"
}