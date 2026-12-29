# ec2 instance id
output "instance_id" {
  value = aws_instance.my_ec2.id
}

# public_ip
output "public_ip" {
  value = aws_instance.my_ec2.public_ip
}