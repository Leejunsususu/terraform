# EC2
variable "myec2_tag" {
  default = {
    Name = "my_ec2"
  }
}

# Security Group
variable "mysegr_tag" {
  default = {
    Name = "my_securitygroup"
  }
}

# vpc_id 
variable "vpc_id" {
  type = string
}
# subnet_id
variable "subnet_id" {
  type = string
}

# key_name 
variable "key_name" {
  type = string
}

# key_path
variable "public_key_path" {
   type = string
   default = "~/.ssh/id_ed25519.pub" 
}