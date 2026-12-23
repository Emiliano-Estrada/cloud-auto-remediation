# Cloud Security Auto-Remediation (AWS)

Detects an S3 bucket with public access protections turned off and fixes it
with Python. Built with Terraform and boto3.

**Status:** Detection and remediation work when run manually. Automatic
triggering is next.

## Why this matters
A public S3 bucket lets anyone on the internet access its contents without
logging in. If it holds sensitive data, such as customer records or
passwords, that is a data leak.

## How it works
1. Terraform creates a bucket with all public access blocked.
2. I turn the protections off on purpose to simulate a mistake.
3. `detect.py` flags the bucket.
4. `remediate.py` turns the protections back on, then checks again.

## Proof
```
> python remediate.py
FOUND  auto-remediation-target-...: disabled -> BlockPublicAcls, IgnorePublicAcls, BlockPublicPolicy, RestrictPublicBuckets
FIXED  auto-remediation-target-...: all public access blocked

> python detect.py
PASS  auto-remediation-target-...: all public access blocked

> terraform plan
No changes. Your infrastructure matches the configuration.
```

## Design decisions
- **Temporary credentials** through `aws login`, so no access keys are stored.
- **Limited scope:** the scripts only check and change buckets starting with
  `auto-remediation-target-`, so they can't touch anything else by accident.
- **Verify after fixing:** a fix isn't trusted until it's checked again.
- **Why not just Terraform?** Terraform only sees resources it manages, and
  only when someone runs it.

## Limitations
- Runs manually.
- Checks bucket-level public access settings only.