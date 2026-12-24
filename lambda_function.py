"""AWS Lambda entry point: fix exposed project buckets and send an alert."""

import os

import boto3

from detect import BUCKET_PREFIX, find_disabled_settings
from remediate import remediate


def lambda_handler(event, context):
    s3 = boto3.client("s3")
    results = []

    for item in s3.list_buckets()["Buckets"]:
        bucket = item["Name"]
        if not bucket.startswith(BUCKET_PREFIX):
            continue

        disabled = find_disabled_settings(s3, bucket)
        if not disabled:
            continue

        remediate(s3, bucket)
        status = "ERROR" if find_disabled_settings(s3, bucket) else "FIXED"
        results.append(f"{status} {bucket}: was disabled -> {', '.join(disabled)}")

    if results:
        boto3.client("sns").publish(
            TopicArn=os.environ["TOPIC_ARN"],
            Subject="S3 auto-remediation alert",
            Message="\n".join(results),
        )

    print(results or "Nothing to fix")
    return {"results": results}