# Hybrid IaC Project – Terraform + CloudFormation

## 1. Project Title
**Hybrid IaC Deployment Using Terraform and AWS CloudFormation**

## 2. Objective
To demonstrate **Infrastructure as Code (IaC)** using a hybrid approach where:
- **Terraform** orchestrates AWS resources and triggers a CloudFormation stack.
- **CloudFormation** provisions an EC2 instance that automatically installs Apache web server and hosts a custom HTML page.
- The final output is a **publicly accessible website** at the EC2 public IP showing your custom HTML, not the default Apache page.

## 3. What is Infrastructure as Code (IaC)?
Infrastructure as Code (IaC) means managing servers, networks, and cloud resources using **code files** instead of manual clicks in the AWS Console.

### Why use IaC?
- Changes are version‑controlled (Git).
- Infrastructure is repeatable and consistent.
- You can destroy and rebuild everything with simple commands (`terraform destroy` → `terraform apply`).

Using **Terraform + CloudFormation together** is a **hybrid IaC pattern**, where Terraform manages orchestration and CloudFormation defines the AWS resource template.

## 4. Architecture Overview
- **Terraform**:
  - Initializes AWS provider.
  - Reads CloudFormation template from disk.
  - Calls AWS API to create a CloudFormation stack.
- **CloudFormation**:
  - Launches an **EC2 instance** (Ubuntu 22.04, t3.micro).
  - Attaches a **security group** allowing HTTP (port 80) and SSH (port 22).
  - Runs a **UserData script** that:
    - Installs Apache (`apache2`).
    - Removes the default Apache page.
    - Writes a custom HTML page to `/var/www/html/index.html`.
    - Restarts Apache to serve the new page.
- **EC2 Instance**:
  - Gets a **public IP**.
  - Apache serves the custom HTML page at `http://<public-ip>`.

## 5. Project Directory Structure
Create this folder layout:

```text
hybrid-iac-project/
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── cloudformation/
│   └── template.yaml
├── docs/
│   └── project-report.md
```

## 6. CloudFormation Template (`cloudformation/template.yaml`)
This file defines the EC2 instance and UserData script.

```yaml
AWSTemplateFormatVersion: '2010-09-09'

Parameters:
  LatestUbuntuAmi:
    Type: AWS::SSM::Parameter::Value<AWS::EC2::Image::Id>
    Default: /aws/service/canonical/ubuntu/server/jammy/stable/current/amd64/hvm/ebs-gp2/ami-id
    Description: "Latest Ubuntu 22.04 LTS AMI for this region"

Resources:
  MyEC2Instance:
    Type: AWS::EC2::Instance
    Properties:
      InstanceType: t3.micro
      ImageId: !Ref LatestUbuntuAmi
      SecurityGroupIds:
        - Ref: WebSecurityGroup
      UserData:
        Fn::Base64: !Sub |
          #!/bin/bash
          set -euo pipefail

          apt update -y
          apt install apache2 -y
          systemctl start apache2
          systemctl enable apache2

          # Remove default Apache page
          rm -f /var/www/html/index.html

          # Write custom HTML
          cat << 'EOF' > /var/www/html/index.html
          <!DOCTYPE html>
          <html>
          <head>
              <title>Hybrid IaC Project</title>
          </head>
          <body>
              <h1>Hybrid IaC Project 🚀</h1>
              <p>Welcome to My Website</p>
          </body>
          </html>
          EOF

          # Permissions
          chown www-data:www-data /var/www/html/index.html
          chmod 644 /var/www/html/index.html

          # Restart Apache to ensure changes take effect
          systemctl restart apache2

  WebSecurityGroup:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupDescription: Allow HTTP and SSH
      SecurityGroupIngress:
        - IpProtocol: tcp
          FromPort: 80
          ToPort: 80
          CidrIp: 0.0.0.0/0
        - IpProtocol: tcp
          FromPort: 22
          ToPort: 22
          CidrIp: 0.0.0.0/0

Outputs:
  PublicIP:
    Description: Public IP of EC2
    Value: !GetAtt MyEC2Instance.PublicIp
```

## 7. Terraform Configuration

### 7.1 `terraform/main.tf`
```hcl
provider "aws" {
  region = "ap-south-1"
}

resource "aws_cloudformation_stack" "cf_stack" {
  name       = "hybrid-iac-stack"
  template_body = file("../cloudformation/template.yaml")
  capabilities  = ["CAPABILITY_NAMED_IAM"]
}
```

### 7.2 `terraform/outputs.tf`
```hcl
output "ec2_public_ip" {
  value = aws_cloudformation_stack.cf_stack.outputs["PublicIP"]
}
```

(You can keep `variables.tf` empty for this basic version.)

## 8. How to Build the Project (Step‑by‑Step)

### Step 1: Initialize Terraform
Run (from `hybrid-iac-project/terraform/`):
```bash
terraform init
```

### Step 2: Apply the Infrastructure
```bash
terraform apply
```
Type `yes` when prompted. Wait until the CloudFormation stack status is `CREATE_COMPLETE`.

### Step 3: Get the Public IP
After apply, Terraform will output:
```text
ec2_public_ip = "123.456.789.012"
```
Copy this IP.

### Step 4: Open the Website
In your browser, open:
```text
http://123.456.789.012
```
You should see:
> **Hybrid IaC Project 🚀**  
> Welcome to My Website

### Step 5: How to Rebuild (Destroy and Recreate)
To start fresh:
```bash
terraform destroy
```
Type `yes`, then:
```bash
terraform apply
```
This will create a new EC2 with a new public IP and your custom page again.

## 9. Expected Output
- CloudFormation stack `hybrid-iac-stack` → status `CREATE_COMPLETE`.
- EC2 instance (t3.micro) with public IP.
- Security group allowing HTTP (80) and SSH (22).
- Opening `http://<public-ip>` shows your custom HTML page.
- `terraform destroy` removes EC2, stack, and security group.

## 10. Resume / Viva Line (One‑Liner)
Implemented an end‑to‑end **Hybrid IaC project** using Terraform and AWS CloudFormation to automate EC2 instance creation with Apache web server hosting a custom HTML page. Achieved full infrastructure provisioning, automation, and deployment without manual intervention.