provider "aws" {
  region = "us-east-2"
}

data "terraform_remote_state" "remoteTFstate" {
  backend = "s3"
  config = {
    bucket = "mybucket-ljs-0821"
    key = "global/s3/terraform.tfstate"
    region = "us-east-2"
    use_lockfile = true
  }
}

resource "aws_instance" "myEC2" {
  ami           = "ami-0f96abf95aafa8434"
  instance_type = "t3.micro"

  tags = {
    Name = "myEC2"
  }
}

resource "aws_s3_bucket" "myTFstate" {
  bucket = "mybucket-ljs-0821"

  tags = {
    Name        = "myTFstate"
  }
}