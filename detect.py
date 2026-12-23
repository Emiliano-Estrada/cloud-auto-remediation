"""Detect S3 buckets in this project that don't fully block public access."""

import sys

import boto3
from botocore.exceptions import ClientError

BUCKET_PREFIX = "auto-remediation-target-"
REQUIRED_SETTINGS = (
    "BlockPublicAcls",
    "IgnorePublicAcls",
    "BlockPublicPolicy",
    "RestrictPublicBuckets",
)


def find_disabled_settings(s3, bucket):
    """Return the public access protections that are turned off."""
    try:
        response = s3.get_public_access_block(Bucket=bucket)
    except ClientError as error:
        if error.response["Error"]["Code"] == "NoSuchPublicAccessBlockConfiguration":
            return list(REQUIRED_SETTINGS)
        raise

    config = response["PublicAccessBlockConfiguration"]
    return [name for name in REQUIRED_SETTINGS if not config.get(name)]


def main():
    s3 = boto3.client("s3")
    buckets = [
        b["Name"]
        for b in s3.list_buckets()["Buckets"]
        if b["Name"].startswith(BUCKET_PREFIX)
    ]

    if not buckets:
        print("No project buckets found.")
        return 2

    findings = 0
    for bucket in buckets:
        disabled = find_disabled_settings(s3, bucket)
        if disabled:
            findings += 1
            print(f"FAIL  {bucket}: disabled -> {', '.join(disabled)}")
        else:
            print(f"PASS  {bucket}: all public access blocked")

    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main())