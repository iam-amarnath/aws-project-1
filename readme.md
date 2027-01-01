***

# AWS-Project-01: Automating Infrastructure Provisioning with Terraform & Apache Web Server Deployment

## Executive Summary
This technical report documents the automated provisioning of a scalable web server infrastructure on AWS using HashiCorp Terraform. By implementing Infrastructure as Code (IaC) principles, the objective was to eliminate manual configuration, ensure environment reproducibility, and deploy a self-configuring Apache HTTP server hosting custom web content.

## Architecture Topology & Infrastructure Design
The deployed architecture represents a standard single-tier public web application topology designed for rapid deployment and testing.


```mermaid
graph TD
    User([External Client / Browser]) -->|HTTP (TCP Port 80)| IGW[AWS Internet Gateway]
    IGW --> Route[VPC Route Table]
    Route --> Subnet[Public Subnet (Availability Zone)]
    subgraph Security Boundary [Network Security Layer]
        SG[Custom Security Group]
    end
    Subnet --> SG
    SG --> EC2[Amazon EC2 Instance t3.micro]
    subgraph Compute & Provisioning [Initialization Phase]
        EC2 --> UserData[User Data bootstrapping]
        UserData --> Apache[Apache HTTPd Service]
    end
    Apache --> Content[/var/www/html/index.html/]
```

### Component Breakdown:
1. **Network Layer:** Utilizes the default Amazon VPC structure routed through an Internet Gateway, placing the compute resource within a public subnet to facilitate direct inbound HTTP traffic.
2. **Compute Resource:** Provisioned an **Amazon EC2 `t3.micro`** instance. The T3 family utilizes burstable general-purpose performance, providing a cost-effective baseline suitable for low-to-medium traffic web hosting.
3. **Provisioning Engine:** **HashiCorp Terraform** acts as the orchestration engine, maintaining state locking and executing declarative API calls to AWS APIs to achieve the desired system state.

## Automated Configuration & Bootstrapping (User Data)
To achieve zero-touch configuration post-provisioning, the instance utilizes a bash bootstrapping script injected via the `user_data` attribute. This script executes with elevated privileges during the initial boot sequence to transition the OS from a generic image to a fully functional web server:
- **Package Repository Synchronization:** Executes `yum update -y` to apply critical security patches and repository metadata updates.
- **Service Installation:** Automatically fetches and installs the Apache HTTP Server daemon (`httpd`).
- **Service Management:** Invokes `systemctl` to initialize the Apache daemon and configures systemd runlevels (`enable`) to ensure persistence across instance reboots.
- **Content Delivery:** Generates a localized HTML document verifying deployment success.

```bash
#!/bin/bash
sudo yum update -y
sudo yum install -y httpd
sudo systemctl start httpd
sudo systemctl enable httpd
echo "<h1>Hello from Amarnath-Terraform!</h1>" > /var/www/html/index.html
```

## Security Configuration & Access Control
Security within this deployment adheres to the principle of least privilege regarding network exposure.

### Identity and Access Management (IAM)
Rather than executing administrative actions via the highly privileged AWS root account, provisioning was executed utilizing a dedicated IAM Administrator entity (`amaradmin`). Access was established via programmatic CLI credentials generated securely through the IAM console, enforcing API authentication standards.

### Network Access Control (Security Groups)
By default, newly instantiated EC2 security groups restrict all inbound traffic. To permit external web browsing while maintaining strict boundary control, a dedicated inbound security rule was engineered:
- **Type:** HTTP
- **Protocol:** TCP
- **Port Range:** 80
- **Source:** `0.0.0.0/0` (Allows unrestricted global IPv4 access to the web root).

*Note:* SSH access (Port 22) was intentionally omitted from the security group configuration to minimize the attack surface, relying entirely on automated bootstrapping for configuration.

## Comprehensive Deployment Methodology

### Phase 1: Environment Initialization & Provider Definition
The workspace was established within a dedicated directory (`aws-terraform-webserver`). To resolve Windows PowerShell encoding anomalies (specifically UTF-16 BOM injection), files were explicitly engineered in UTF-8 format. The `provider.tf` file establishes the declarative link to the AWS API, targeting the `ap-south-2` (Hyderabad) region to optimize latency.

**`provider.tf`**
```hcl
provider "aws" {
  region = "ap-south-2"
}
```

### Phase 2: Resource Declaration
The core infrastructure blueprint was established within `main.tf`. The configuration selects an Amazon Linux 2023 AMI compatible with the ap-south-2 architecture and binds the previously discussed bootstrapping logic and security tagging.

**`main.tf`**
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

### Phase 3: Execution & State Convergence
The deployment lifecycle was managed through standard Terraform CLI workflows:
1. **Initialization:** `terraform init` downloaded the necessary AWS provider plugins and initialized the backend state storage.
2. **Execution Planning:** `terraform plan` evaluated the declarative code against existing cloud state, generating an execution map detailing the creation of exactly one compute resource.
3. **Apply:** `terraform apply` executed the API transactional requests, resulting in successful infrastructure provisioning.

## Operational Best Practices & Cost Optimization Notes
To maintain enterprise-grade standards, specific operational considerations were integrated into the lifecycle of this project:

### Cost Management
- **Instance Sourcing:** The selection of the `t3.micro` instance falls within the AWS Free Tier constraints (for eligible accounts), mitigating financial overhead during the evaluation phase.
- **Resource Lifecycle Termination:** To prevent unexpected billing anomalies resulting from continuous resource allocation, the environment lifecycle is terminated post-validation using `terraform destroy`. This ensures clean state de-provisioning and releases all associated elastic IP allocations and compute reservations.

### State Management Security
Terraform tracks infrastructure state within the `terraform.tfstate` file. In a production environment, this file contains sensitive mapping data and must be migrated to a remote, locked backend (such as an S3 bucket with DynamoDB state locking). For this local development cycle, local state integrity was maintained strictly within the working directory.

## Verification & Troubleshooting
Post-deployment validation was conducted by querying the compute instance's assigned Public IPv4 address via standard HTTP GET requests. Initial connection timeouts were successfully resolved by verifying the association of the custom Port 80 Security Group rules. Successful rendering of the custom HTML string confirms operational readiness of both the underlying virtualized hardware and the application layer.

***
