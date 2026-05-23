# Cloud Security Monitoring Project

This repository contains the infrastructure as code (IaC) and serverless function logic for a Cloud Security Monitoring environment using AWS Free Tier services.

## Architecture & Tools

*   **Amazon Web Services (AWS) Free Tier**: Leveraging cost-effective solutions for learning and small-scale deployment.
*   **AWS CloudTrail**: Logs all API calls and management events across the AWS account.
*   **Amazon GuardDuty**: Continuously monitors for malicious activity and unauthorized behavior.
*   **AWS EventBridge (CloudWatch Events)**: Acts as the routing engine, catching specific CloudTrail logs and GuardDuty findings.
*   **AWS Lambda**: A serverless Python function that processes these events and logs them (or could be extended to send SNS/Slack alerts).
*   **Amazon S3**: Secure storage for CloudTrail logs.

## Security Features

1.  **Misconfiguration Detection**: 
    Monitors S3 bucket events (e.g., `PutBucketAcl`, `DeleteBucketPublicAccessBlock`) to detect if an S3 bucket is accidentally made public.
2.  **Failed Login Alerts**: 
    Monitors CloudTrail for AWS Management Console sign-in failures (`ConsoleLogin` with `Failure`).
3.  **Suspicious Activity Monitoring**: 
    Utilizes GuardDuty to detect anomalies such as unexpected API calls, cryptocurrency mining, or communication with known malicious IP addresses.

## Directory Structure

*   `terraform/`: Contains the Terraform configuration files (`main.tf`) to provision the AWS resources automatically.
*   `src/`: Contains the Python code for the AWS Lambda function (`lambda_function.py`) that handles the security events.
*   `dashboard/`: Contains a mock UI representation of the Security Dashboard for portfolio or presentation purposes.

## Deployment Instructions

### Prerequisites
*   [Terraform](https://developer.hashicorp.com/terraform/downloads) installed.
*   AWS CLI configured with your credentials (`aws configure`).

### Steps
1. Navigate to the `terraform` directory:
   ```bash
   cd terraform
   ```
2. Initialize Terraform:
   ```bash
   terraform init
   ```
3. Review the deployment plan:
   ```bash
   terraform plan
   ```
4. Apply the configuration to create the resources in your AWS account:
   ```bash
   terraform apply
   ```

*Note: While this project targets the AWS Free Tier, Amazon GuardDuty is a paid service with a 30-day free trial. Be sure to tear down resources using `terraform destroy` when you are done to avoid unexpected charges.*
