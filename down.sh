#!/bin/bash

echo "Initializing full AWS resource teardown..."

[ -f instance_id.txt ] && INSTANCE_ID=$(cat instance_id.txt)
[ -f sg_id.txt ] && SG_ID=$(cat sg_id.txt)
[ -f igw_id.txt ] && IGW_ID=$(cat igw_id.txt)
[ -f subnet_id.txt ] && SUBNET_ID=$(cat subnet_id.txt)
[ -f vpc_id.txt ] && VPC_ID=$(cat vpc_id.txt)

if [ ! -z "$INSTANCE_ID" ]; then
    echo "Terminating EC2 instance ($INSTANCE_ID)..."
    aws ec2 terminate-instances --instance-ids $INSTANCE_ID > /dev/null
    aws ec2 wait instance-terminated --instance-ids $INSTANCE_ID
    echo "Instance terminated successfully."
fi

if [ ! -z "$SG_ID" ]; then
    echo "Deleting Security Group..."
    aws ec2 delete-security-group --group-id $SG_ID > /dev/null
fi

if [ ! -z "$IGW_ID" ] && [ ! -z "$VPC_ID" ]; then
    echo "Detaching and deleting Internet Gateway..."
    aws ec2 detach-internet-gateway --internet-gateway-id $IGW_ID --vpc-id $VPC_ID > /dev/null
    aws ec2 delete-internet-gateway --internet-gateway-id $IGW_ID > /dev/null
fi

if [ ! -z "$SUBNET_ID" ]; then
    echo "Deleting Subnet..."
    aws ec2 delete-subnet --subnet-id $SUBNET_ID > /dev/null
fi

if [ ! -z "$VPC_ID" ]; then
    echo "Deleting VPC..."
    aws ec2 delete-vpc --vpc-id $VPC_ID > /dev/null
fi

echo "Removing SSH Key Pair from AWS..."
aws ec2 delete-key-pair --key-name "my-stack-key" > /dev/null

# Clean up local tracking files
rm -f *_id.txt my-stack-key.pem
echo "AWS environment is fully clean. Running costs reduced to 0."