# Cloud Security Auto-Remediation (AWS)

Automatically detects an S3 bucket with public access protections turned off,
fixes it, and sends an email alert. Built with Terraform, Python and AWS Lambda.

This repo also includes a [hardened S3 ingestion layer](ingestion-layer/README.md),
which focuses on preventing bad access up front.

## Why this matters
A public S3 bucket lets anyone on the internet access its contents without
logging in. If it holds sensitive data, such as customer records or
passwords, that is a data leak.

## Architecture
```mermaid
flowchart LR
    E[EventBridge<br>every 5 minutes] --> L[Lambda<br>Python]
    L -->|check and fix| S[S3 bucket]
    L -->|when it fixes something| N[SNS]
    L -.->|metrics| C[CloudWatch alarms]
    C -->|errors or not running| N
    N --> M[Email alert]
```

## Example result
```
FIXED auto-remediation-target-...: was disabled -> BlockPublicAcls,
IgnorePublicAcls, BlockPublicPolicy, RestrictPublicBuckets
```

## Design decisions
- **Least privilege:** the function can change public access settings only on
  buckets starting with `auto-remediation-target-`.
- **Limited blast radius:** other buckets, including ones that are public on
  purpose, are left alone.
- **Verify after fixing:** settings are re-read to confirm the change.
- **Monitor the monitor:** alarms cover the function crashing or not running.
- **No stored access keys:** local work uses temporary `aws login` credentials.

## Limitations
- A mistake can stay exposed for up to about 5 minutes.
- Checks bucket-level public access settings only.

## What went wrong along the way
- The first alert never arrived because the email subscription was still
  pending confirmation.

## Secure ingestion layer
A separate Terraform project with its own state, in
[`ingestion-layer/`](ingestion-layer/README.md). It deploys an S3 bucket for
untrusted inbound data with public access blocked, TLS required, explicit
SSE-KMS on uploads, versioning and lifecycle rules.

The auto-remediation function does not manage this bucket.