# AWS Infrastructure Automation with Cost Control

A shell-scripting solution for quickly spinning up and tearing down cloud infrastructure, while keeping environments protected from unexpected cloud spend. Built with enterprise architectural guidelines in mind, primarily for sandbox testing.

## Features

- **One-Click Deployment (`up.sh`):** Provisions a custom VPC, Internet Gateway, public subnets, security groups, and an EC2 instance (`t3.micro`) automatically.
- **Clean Destruction (`down.sh`):** Removes every created resource in the correct dependency order, so nothing gets left behind or keeps generating hidden costs.
- **FinOps & Cost Management:** Sets up AWS Budgets via CLI with a strict $2 monthly threshold, connected to an AWS SNS topic for instant email alerts.
- **IAM Security:** Runs through a fully isolated execution path using a limited IAM user instead of the root account.

## Prerequisites

- Arch Linux or another Linux environment
- AWS CLI installed and configured
- A valid IAM user with programmatic access

## How to Use

1. Clone the repo.
2. Run `./up.sh` to build the stack and enable cost monitoring.
3. Run `./down.sh` to fully clean up your AWS environment.