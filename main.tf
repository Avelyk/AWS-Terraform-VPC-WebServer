# Fetch the latest Amazon Linux 2023 AMI automatically
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

# 1. Custom Virtual Private Cloud (VPC)
resource "aws_vpc" "portfolio_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "avelyk-terraform-vpc"
  }
}

# 2. Internet Gateway for external traffic
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.portfolio_vpc.id

  tags = {
    Name = "avelyk-terraform-igw"
  }
}

# 3. Public Subnet
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.portfolio_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-southeast-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "avelyk-public-subnet-1a"
  }
}

# 4. Route Table & Default Internet Route
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.portfolio_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "avelyk-public-rt"
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# 5. Security Group (Least-Privilege: HTTP Port 80 inbound only, no open SSH)
resource "aws_security_group" "web_sg" {
  name        = "avelyk-web-sg"
  description = "Allow inbound HTTP traffic on port 80"
  vpc_id      = aws_vpc.portfolio_vpc.id

  ingress {
    description = "HTTP from Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic for package updates"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "avelyk-web-sg"
  }
}

# 6. EC2 Instance Bootstrapped with Nginx via User Data
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y nginx
              systemctl start nginx
              systemctl enable nginx
              cat <<HTML > /usr/share/nginx/html/index.html
              <!DOCTYPE html>
              <html>
              <head><title>Deployed via Terraform</title></head>
              <body style="font-family: sans-serif; text-align: center; margin-top: 80px; background: #0f172a; color: #f8fafc;">
                <h1>Provisioned Automatically with Terraform on AWS</h1>
                <p>Custom VPC &bull; Public Subnet &bull; Security Group &bull; EC2 (Amazon Linux 2023) &bull; Nginx</p>
              </body>
              </html>
              HTML
              EOF

  tags = {
    Name = "avelyk-terraform-nginx"
  }
}