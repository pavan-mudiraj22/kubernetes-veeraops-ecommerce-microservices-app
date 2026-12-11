
############################
# RDS SECURITY GROUP
############################

resource "aws_security_group" "rds_sg" {

  name        = "eks-rds-sg"
  description = "Allow MySQL from EKS VPC"
  vpc_id      = aws_vpc.eks_vpc.id

  ingress {
    description = "MySQL access"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "eks-rds-sg"
  }
}

############################
# RDS SUBNET GROUP
############################

resource "aws_db_subnet_group" "sub-grp" {

  name = "eks-rds-subnet-group"

  subnet_ids = [
    aws_subnet.private1.id,
    aws_subnet.private2.id
  ]

  tags = {
    Name = "My DB subnet group"
  }
}

############################
# RDS MYSQL INSTANCE
############################

resource "aws_db_instance" "rds" {

  allocated_storage = 20
  identifier        = "microservices-rds"

  db_subnet_group_name = aws_db_subnet_group.sub-grp.name

  engine         = "mysql"
  engine_version = "8.4.8"
  instance_class = "db.t3.micro"

  multi_az = true

  db_name  = "mydb"
  username = "admin"
  password = "Cloud123"

  vpc_security_group_ids = [
    aws_security_group.rds_sg.id
  ]

  publicly_accessible = false

  backup_retention_period = 1

  storage_encrypted = true

  skip_final_snapshot = true

  tags = {
    DB_identifier = "book-rds"
    Environment   = "dev"
    Project       = "eks-project"
  }
}

############################
# OUTPUTS
############################

output "rds_endpoint" {
  value = aws_db_instance.rds.endpoint
}

output "rds_address" {
  value = aws_db_instance.rds.address
}
