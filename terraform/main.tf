provider "aws" {
  region = "ap-south-1"
}

resource "aws_cloudformation_stack" "cf_stack" {
  name = "hybrid-iac-stack"

  template_body = file("../cloudformation/template.yaml")

  capabilities = ["CAPABILITY_NAMED_IAM"]
}