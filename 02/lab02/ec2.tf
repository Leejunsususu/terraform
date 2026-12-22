# Provider 설정
provider "aws" {
  region = "us-east-2"
}

# EC2 인스턴스 AMI ID를 위한 Data Source 조회
# * Amazon Linux 2023 AMI
data "aws_ami" "amazonLinux" {
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"]
}

# AWS key pair
resource "aws_key_pair" "deployer" {
  key_name   = "mykeypair"
  public_key = file("~/.ssh/mykeypair.pub")
}

# Security Group
resource "aws_security_group" "allow_ssh" {
  name        = "allow-ssh-22"
  description = "Allow SSH inbound traffic on port 22"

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
}


# EC2 생성
resource "aws_instance" "myInstance" {
  ami           = data.aws_ami.amazonLinux.id
  instance_type = "t3.micro"

  tags = {
    Name = "myInstance"
  }
}

output "ami_id" {
    value = aws_instance.myInstance.ami
    description = "Amazone Linux 2023 AMI ID"
}
