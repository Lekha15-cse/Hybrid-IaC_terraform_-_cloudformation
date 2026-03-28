# Troubleshooting – Hybrid IaC Project

## 1. Site shows Apache default page
**Cause**:  
- The default Apache page still exists, or UserData script did not replace `/var/www/html/index.html`.

**Fix**:  
- Ensure `template.yaml` UserData contains:
  ```bash
  rm -f /var/www/html/index.html
  ```
- Ensure custom HTML is written to `/var/www/html/index.html` (not elsewhere).
- Run `terraform destroy` and `terraform apply` to get a fresh EC2.

## 2. Site not accessible at all
**Cause**:  
- Security group does not allow HTTP (port 80) or EC2 is not running.

**Fix**:  
- Check `SecurityGroupIngress` in `template.yaml` for:
  ```yaml
  - IpProtocol: tcp
    FromPort: 80
    ToPort: 80
    CidrIp: 0.0.0.0/0
  ```
- Confirm EC2 instance status is `running` in AWS Console.

## 3. UserData script fails
**Cause**:  
- Syntax error, wrong indentation, or wrong commands (e.g., `yum` on Ubuntu).

**Fix**:  
- Always use `apt` for Ubuntu (`apt update -y`, `apt install apache2 -y`).
- Use `set -euo pipefail` in UserData to catch errors early.
- After `terraform apply`, SSH into EC2 and check:
  ```bash
  sudo systemctl status apache2
  sudo cat /var/www/html/index.html
  ```