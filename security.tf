resource "aws_security_group" "nginx" {
  name        = "telecom-nginx-sg"
  description = "Security group for telecom Nginx proxy"
  vpc_id      = data.aws_vpc.existing.id
  # Allow HTTP from private subnet for package downloads
  ingress {
    description = "Allow HTTP from private subnet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.private_subnet_cidr]
  }

  # Allow HTTP from customers
  ingress {
    description = "Allow public HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow SSH only from your public IP
  ingress {
    description = "Allow SSH from administrator"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["223.185.38.34/32"]
  }
  # Allow HTTPS from private subnet for package downloads
  ingress {
    description = "Allow HTTPS from private subnet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.private_subnet_cidr]
  }

  ingress {
    description = "Allow public HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "telecom-nginx-sg"
    Project = "telecom-monitoring"
  }
}

resource "aws_security_group" "backend" {
  name        = "telecom-backend-sg"
  description = "Security group for private Apache servers"
  vpc_id      = data.aws_vpc.existing.id

  # Allow HTTP only from Nginx
  ingress {
    description     = "Allow HTTP from Nginx"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.nginx.id]
  }

  # Allow SSH only through Nginx
  ingress {
    description     = "Allow SSH through Nginx"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.nginx.id]
  }

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "telecom-backend-sg"
    Project = "telecom-monitoring"
  }
}
