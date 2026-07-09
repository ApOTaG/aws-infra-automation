#!/bin/bash

set -e

echo "Starting AWS stack deployment..."

VPC_ID=$(aws ec2 create-vpc --cidr-block 10.0.0.0/16 --output text --query 'Vpc.VpcId')
echo "Created VPC: $VPC_ID"
echo $VPC_ID > vpc_id.txt

SUBNET_ID=$(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block 10.0.1.0/24 --availability-zone eu-central-1a --output text --query 'Subnet.SubnetId')
echo "Created Subnet: $SUBNET_ID"
echo $SUBNET_ID > subnet_id.txt

IGW_ID=$(aws ec2 create-internet-gateway --output text --query 'InternetGateway.InternetGatewayId')
aws ec2 attach-internet-gateway --vpc-id $VPC_ID --internet-gateway-id $IGW_ID
echo "Created and attached Internet Gateway: $IGW_ID"
echo $IGW_ID > igw_id.txt

ROUTE_TABLE_ID=$(aws ec2 describe-route-tables --filters "Name=vpc-id,Values=$VPC_ID" --output text --query 'RouteTables[0].RouteTableId')
aws ec2 create-route --route-table-id $ROUTE_TABLE_ID --destination-cidr-block 0.0.0.0/0 --gateway-id $IGW_ID > /dev/null
echo "Internet routing configured successfully."

SG_ID=$(aws ec2 create-security-group --group-name "my-stack-sg" --description "SSH access" --vpc-id $VPC_ID --output text --query 'GroupId')
aws ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 22 --cidr 0.0.0.0/0 > /dev/null
echo "Created Security Group: $SG_ID (Port 22 opened for SSH)"
echo $SG_ID > sg_id.txt

aws ec2 create-key-pair --key-name "my-stack-key" --query 'KeyMaterial' --output text > my-stack-key.pem
chmod 400 my-stack-key.pem
echo "Created SSH Key: my-stack-key.pem"

AMI_ID=$(aws ec2 describe-images --owners 099720109477 --filters "Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*" --query "Images | sort_by(@, &CreationDate) | [-1].ImageId" --output text)

INSTANCE_ID=$(aws ec2 run-instances \
    --image-id $AMI_ID \
    --instance-type t3.micro \
    --key-name "my-stack-key" \
    --security-group-ids $SG_ID \
    --subnet-id $SUBNET_ID \
    --associate-public-ip-address \
    --output text --query 'Instances[0].InstanceId')

echo "Provisioning instance (ID: $INSTANCE_ID)... Waiting for public IP allocation..."
echo $INSTANCE_ID > instance_id.txt

aws ec2 wait instance-running --instance-ids $INSTANCE_ID

PUBLIC_IP=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --output text --query 'Reservations[0].Instances[0].PublicIpAddress')

echo "AWS Stack deployed successfully!"
echo "--------------------------------"
echo "Connect to your server via SSH:"
echo "ssh -i my-stack-key.pem ubuntu@$PUBLIC_IP"
echo "--------------------------------"