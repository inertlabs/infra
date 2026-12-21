#!/usr/bin/env bash
#
# Create the S3 bucket that holds Terraform state for every environment. Run once, with
# credentials that can create buckets; the bucket isn't managed by the state it holds.
# Safe to re-run: each setting is applied again.

set -euo pipefail

BUCKET="${BUCKET:-heliumedu-terraform-state}"

if aws s3api head-bucket --bucket "$BUCKET" 2>/dev/null; then
    echo "Bucket $BUCKET exists"
else
    echo "Creating $BUCKET ..."
    aws s3api create-bucket --bucket "$BUCKET" --region us-east-1 --object-ownership BucketOwnerEnforced
fi

aws s3api put-public-access-block --bucket "$BUCKET" --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws s3api put-bucket-versioning --bucket "$BUCKET" --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket "$BUCKET" --server-side-encryption-configuration \
    '{"Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}, "BucketKeyEnabled": true}]}'
aws s3api put-bucket-lifecycle-configuration --bucket "$BUCKET" --lifecycle-configuration \
    '{"Rules": [{"ID": "expire-old-state-versions", "Status": "Enabled", "Filter": {},
      "NoncurrentVersionExpiration": {"NoncurrentDays": 90},
      "AbortIncompleteMultipartUpload": {"DaysAfterInitiation": 7}}]}'
aws s3api put-bucket-tagging --bucket "$BUCKET" --tagging 'TagSet=[{Key=Environment,Value=global}]'

echo "✓ $BUCKET ready"
