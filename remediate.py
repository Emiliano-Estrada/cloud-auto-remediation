"""Turn public access protections back on for project buckets that fail."""

import sys

import boto3

from detect import BUCKET_PREFIX, REQUIRED_SETTINGS, find_disabled_settings


def remediate(s3, bucket):
    """Block all public access on one bucket."""
    s3.put_public_access_block(
        Bucket=bucket,
        PublicAccessBlockConfiguration={name: True for name in REQUIRED_SETTINGS},
    )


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

    failures = 0
    for bucket in buckets:
        disabled = find_disabled_settings(s3, bucket)
        if not disabled:
            print(f"PASS   {bucket}: nothing to fix")
            continue

        print(f"FOUND  {bucket}: disabled -> {', '.join(disabled)}")
        remediate(s3, bucket)

        # Never assume a fix worked. Check again.
        if find_disabled_settings(s3, bucket):
            failures += 1
            print(f"ERROR  {bucket}: still exposed, investigate")
        else:
            print(f"FIXED  {bucket}: all public access blocked")

    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())