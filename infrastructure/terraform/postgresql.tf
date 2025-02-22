# Security group for PostgreSQL
resource "aws_security_group" "postgresql" {
  name        = "postgresql-sg"
  description = "Security group for PostgreSQL master-slave"
  vpc_id      = aws_vpc.main.id

  # Allow PostgreSQL traffic between instances
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.public_subnet_cidr]
    self        = true
  }

  # Allow PostgreSQL traffic from anywhere
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    self        = true
  }

  # Allow SSH access
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "postgresql-sg"
  }
}

# Create key pair for SSH access
resource "aws_key_pair" "movierama" {
  key_name   = "movierama-key"
  public_key = file("~/.ssh/movierama-key.pub")
}

# Master instance
resource "aws_instance" "postgresql_master" {
  ami           = "ami-0c7217cdde317cfec" # Ubuntu 22.04 LTS
  instance_type = var.db_instance_type
  subnet_id     = aws_subnet.public.id

  vpc_security_group_ids = [aws_security_group.postgresql.id]

  root_block_device {
    volume_size = 20
  }

  key_name = aws_key_pair.movierama.key_name

  tags = {
    Name = "postgresql-master"
    Role = "master"
  }
}

# Slave instance
resource "aws_instance" "postgresql_slave" {
  ami           = "ami-0c7217cdde317cfec" # Ubuntu 22.04 LTS
  instance_type = var.db_instance_type
  subnet_id     = aws_subnet.public.id

  vpc_security_group_ids = [aws_security_group.postgresql.id]

  root_block_device {
    volume_size = 20
  }

  key_name = aws_key_pair.movierama.key_name

  tags = {
    Name = "postgresql-slave"
    Role = "slave"
  }
}
