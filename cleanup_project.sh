#!/bin/bash
set -e

AWS_REGION="us-east-2"
SNS_TOPIC_NAME="resume-mailer-vburhans"
GEMINI_KEY_PARAM="/itmo-444/gemini-api-key"

echo "== Finding SNS topic =="
SNS_TOPIC_ARN=$(aws sns list-topics \
  --region "$AWS_REGION" \
  --query "Topics[?ends_with(TopicArn, ':${SNS_TOPIC_NAME}')].TopicArn | [0]" \
  --output text)

if [ "$SNS_TOPIC_ARN" != "None" ] && [ -n "$SNS_TOPIC_ARN" ]; then
  echo "Deleting SNS topic: $SNS_TOPIC_ARN"
  aws sns delete-topic --topic-arn "$SNS_TOPIC_ARN" --region "$AWS_REGION"
else
  echo "SNS topic not found; skipping."
fi

echo "== Deleting SSM parameter =="
aws ssm delete-parameter \
  --name "$GEMINI_KEY_PARAM" \
  --region "$AWS_REGION" 2>/dev/null || echo "SSM parameter not found; skipping."

echo "Cleanup of outside-stack resources complete."
