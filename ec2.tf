provider "aws" {
    region = "ap-south-1"
}

resource "aws_instance" "my_ec2" {
    ami = "ami-088eb9d59b000755d"
    instance_type = "c7i-flex.large"
    key_name = "nodejs-docker-kp"

    tags = {
        Name = "My-Terraform-EC2"
    }
}