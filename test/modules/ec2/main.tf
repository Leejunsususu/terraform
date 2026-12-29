# EC2
resource "aws_instance" "my_ec2" {
  ami           = data.aws_ami.my_ami.id
  instance_type = "t3.micro"
  subnet_id = var.subnet_id
  vpc_security_group_ids = [aws_security_group.my_securitygroup.id]
  associate_public_ip_address = true
  tags = var.myec2_tag
}

# key pair
resource "aws_key_pair" "my_keypair" {
  key_name   = var.key_name
  public_key = file(pathexpand(var.public_key_path))
}


# ami
data "aws_ami" "my_ami" {
  most_recent      = true
  owners           = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*.0-kernel-6.18-x86_64"]
  }
}

# security group
resource "aws_security_group" "my_securitygroup" {
  name        = "my-ec2-http-ssh"
  description = "Allow 80,22 inbound traffic and all outbound traffic"
  vpc_id      = var.vpc_id

  tags = var.mysegr_tag
}

resource "aws_vpc_security_group_ingress_rule" "my_segr22" {
  security_group_id = aws_security_group.my_securitygroup.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "my_segr80" {
  security_group_id = aws_security_group.my_securitygroup.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "my_segroutbound" {
  security_group_id = aws_security_group.my_securitygroup.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" 
}
