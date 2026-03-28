output "ec2_public_ip" {
  value = aws_cloudformation_stack.cf_stack.outputs["PublicIP"]
}