***

# AWS-Project-01: Hosting a Simple Web Server using Terraform

In this project, I deployed a single EC2 instance on AWS using Terraform to host a simple web server. By using Infrastructure as Code (IaC), I automated the setup process and ensured the server was publicly accessible to host a custom webpage.

## Technologies Used
- **AWS**: Cloud provider to host the infrastructure.
- **Terraform**: Infrastructure as Code tool to provision and manage resources.
- **Apache HTTP Server**: Web server software installed via user data to serve the HTML content.


```mermaid
graph TD
    USER[User / Browser] -->|HTTP Request (Port 80)| IGW(Internet Gateway)
    IGW --> SG{Security Group (Port 80 Allowed)}
    SG --> EC2[EC2 Instance (t3.micro)]
    subgraph AWS Cloud [AWS Cloud (ap-south-2)]
        SG
        EC2
    end
    subgraph Apache Server [User Data Initialization]
        EC2 --> Apache[Install & Start Apache]
        Apache --> HTML[Serve index.html]
    end
```

## Prerequisites
- An AWS account.
- AWS CLI installed and configured.
- VS Code (or any code editor) with proper file encoding settings.

## Step 1: Project Setup & AWS Configuration
I started by creating a dedicated project directory on my local machine and initializing it for Terraform:
```bash
mkdir aws-terraform-webserver
cd aws-terraform-webserver
terraform init
```
To connect Terraform to my AWS account, I generated an Access Key and Secret Key via the IAM console (for my `amaradmin` user) and configured the CLI:
```bash
aws configure
```

## Step 2: Defining the Provider
I created a `provider.tf` file to specify the AWS region. I used the `ap-south-2` (Hyderabad) region.

*Troubleshooting Tip:* I encountered encoding errors due to Windows PowerShell creating files in UTF-16. I resolved this by ensuring both configuration files were explicitly saved in **UTF-8** format in VS Code.

**provider.tf:**
```hcl
provider "aws" {
  region = "ap-south-2"
}
```

## Step 3: Creating the EC2 Instance Configuration
I created a `main.tf` file to define the EC2 instance (using a `t3.micro` instance type). I included a `user_data` script to automatically update the system, install the Apache web server (`httpd`), start the service, and create a custom `index.html` file.

**main.tf:**
```hcl
resource "aws_instance" "example" {
  ami           = "ami-013f91d7f79da8fd1" 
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
```

## Step 4: Applying the Configuration
After verifying the configuration, I applied it to provision the infrastructure on AWS:
```bash
terraform plan
terraform apply
```
After confirming with `yes`, Terraform successfully created the EC2 instance.

## Step 5: Configuring Network Access & Verification
Initially, I could not access the instance via its public IP. To fix this, I updated the instance's security group in the AWS Management Console by adding an inbound rule:
- **Type:** HTTP
- **Port:** 80
- **Source:** 0.0.0.0/0 (Anywhere-IPv4)

Finally, I navigated to `http://<YOUR-PUBLIC-IP>` in my browser and successfully verified that the page displayed **"Hello from Amarnath-Terraform!"**.

## Cleanup Note
To avoid ongoing AWS costs after testing is complete, I can remove all created resources by running:
```bash
terraform destroy
```

***
