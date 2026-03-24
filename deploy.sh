#!/bin/bash

set -e  # Exit on error

# ── Config ─────────────────────────────────────────────
STACK_NAME="shared-artifact-bootstrap"
TEMPLATE_FILE="artifact-bootstrap.yaml"
REGION="us-east-1"   # Change if needed

# Default bucket name (can override via argument)
DEFAULT_BUCKET_NAME="shared-artifact-bucket-$(date +%s)"

# ── Input Handling ─────────────────────────────────────
BUCKET_NAME="${1:-$DEFAULT_BUCKET_NAME}"

echo "🚀 Deploying Bootstrap Stack..."
echo "Stack Name : $STACK_NAME"
echo "Region     : $REGION"
echo "Bucket     : $BUCKET_NAME"

# ── Validate Template ──────────────────────────────────
echo "🔍 Validating template..."
aws cloudformation validate-template \
  --template-body file://$TEMPLATE_FILE \
  --region $REGION

# ── Deploy Stack ───────────────────────────────────────
echo "📦 Deploying stack..."
aws cloudformation deploy \
  --template-file $TEMPLATE_FILE \
  --stack-name $STACK_NAME \
  --parameter-overrides BucketName=$BUCKET_NAME \
  --capabilities CAPABILITY_NAMED_IAM \
  --region $REGION \
  --no-fail-on-empty-changeset

# ── Show Outputs ───────────────────────────────────────
echo "📤 Fetching stack outputs..."

aws cloudformation describe-stacks \
  --stack-name $STACK_NAME \
  --region $REGION \
  --query "Stacks[0].Outputs"

echo "✅ Deployment completed successfully!"