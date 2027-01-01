resource "aws_instance" "example" {
  ami        = "ami-013f91d7f79da8fd1"  # Replace this with the latest Amazon Linux AMI in your region
  instance_type = "t3.micro"

user_data = <<-EOF
#!/bin/bash
sudo yum update -y
sudo yum install -y httpd
sudo systemctl start httpd
sudo systemctl enable httpd
echo "<h1>Hello from Amarnath-Terraform!</h1>" > /var/www/html/index.html
EOF

  tags = {
 Name = "SimpleWebServer"
  }
}