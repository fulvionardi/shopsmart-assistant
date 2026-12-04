#!/bin/bash
# Builds and deploys everything. Secrets are read from backend/.env.local.
set -euo pipefail
cd "$(dirname "$0")"
export AWS_DEFAULT_REGION="${AWS_REGION:-eu-central-1}"
STACK=freshmart

aws() { uvx --from awscli aws "$@"; }
output() {
  aws cloudformation describe-stacks --stack-name "$STACK" --output text \
    --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue"
}

aws sts get-caller-identity > /dev/null  # stop early if not signed in
./build.sh
source ../backend/.env.local

uvx --from aws-sam-cli sam deploy \
  --template-file template.yaml --stack-name "$STACK" --region "$AWS_DEFAULT_REGION" \
  --resolve-s3 --capabilities CAPABILITY_IAM --confirm-changeset --no-fail-on-empty-changeset \
  --parameter-overrides \
    "OpenRouterApiKey=$OPENROUTER_API_KEY" \
    "TursoDatabaseUrl=$TURSO_DATABASE_URL" \
    "TursoAuthToken=$TURSO_AUTH_TOKEN"

aws s3 sync .build/site "s3://$(output SiteBucketName)" --delete
aws cloudfront create-invalidation --distribution-id "$(output DistributionId)" --paths "/*" > /dev/null
echo "Live at $(output SiteUrl)"
