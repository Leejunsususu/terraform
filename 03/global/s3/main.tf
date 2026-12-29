provider "aws" {
  region = var.aws_region
}

resource "aws_s3_bucket" "myTFstate" {
  bucket = "mybucket-ljs-0821"
  force_destroy = true

  tags = {
    Name        = "myTFstate"
  }
}

terraform {
  backend "s3" {
    bucket = "mybucket-ljs-0821"
    key    = "global/s3/terraform.tfstate"
    region = "us-east-2"
    use_lockfile = true
  }
}


