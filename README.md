# Terraform
🚀 Getting Started with Terraform on AWS Cloud – A Complete Guide
🌍 Introduction

Infrastructure as Code (IaC) has become a cornerstone of modern cloud management. Among IaC tools, Terraform (by HashiCorp) stands out because it is cloud-agnostic, declarative, and scalable.

In this guide, we’ll focus on Terraform with AWS Cloud, covering:

What Terraform is and why it’s useful.

How Terraform works with AWS.

Key concepts (Providers, Resources, State).

Step-by-step tutorial: Deploy an EC2 instance.

Best practices and real-world tips.

🔑 What is Terraform?

Terraform is an open-source IaC tool that allows you to:

Define infrastructure in configuration files (HCL).

Manage multiple cloud providers with one tool.

Apply changes in a predictable way.

Instead of clicking in the AWS console, Terraform automates provisioning, scaling, and destroying resources.

🛠 How Terraform Works with AWS

Terraform interacts with AWS via the AWS Provider.

Workflow:

Write → Define resources (e.g., EC2, S3, VPC) in .tf files.

Plan → Terraform shows the execution plan (terraform plan).

Apply → Terraform provisions resources in AWS (terraform apply).

Manage → Update code, and Terraform reconciles the differences.

📚 Key Concepts

Provider: Plugin to manage AWS resources. (provider aws { region = us-east-1 })

Resource: AWS services (EC2, S3, VPC).

State: Terraform’s record of resources it manages. Stored locally or remotely (e.g., S3 + DynamoDB).

Module: Reusable blocks of Terraform code.

🖥 Hands-On: Deploy an EC2 Instance with Terraform
Step 1 – Install Terraform

Download Terraform from terraform.io
.
Verify:

terraform -v

Step 2 – Configure AWS Credentials

Terraform uses AWS CLI credentials:

aws configure


Enter Access Key, Secret Key, Region.

Step 3 – Create Terraform Files

📄 main.tf

provider aws {
  region = us-east-1
}

resource aws_instance my_ec2 {
  ami           = ami-0c55b159cbfafe1f0 # Amazon Linux 2 AMI ID
  instance_type = t2.micro
  key_name      = my-key

  tags = {
    Name = Terraform-EC2
  }
}

Step 4 – Initialize Terraform
terraform init

Step 5 – Preview Plan
terraform plan

Step 6 – Apply Changes
terraform apply


Type yes → Terraform creates the EC2 instance.

Step 7 – Verify

Go to AWS Console → EC2 → Instances → See your new instance.

Step 8 – Destroy (Optional)
terraform destroy

📂 Organizing Terraform Projects

Use separate .tf files (provider.tf, variables.tf, outputs.tf).

Store state remotely (S3 + DynamoDB lock).

Use workspaces for environments (dev, staging, prod).

✅ Best Practices

Use variables for reusability.

Enable remote backend for team collaboration.

Use Terraform modules to organize large projects.

Apply the principle of least privilege for IAM roles.

Commit code to Git → enable CI/CD pipelines.
