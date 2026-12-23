# Cloud Security Auto-Remediation (AWS)

Detects security misconfigurations in AWS and fixes them automatically.
Built with Terraform and Python.

**Status:** In progress

## Why this matters
A public S3 bucket lets anyone on the internet access its contents without
logging in. If it holds sensitive data, such as customer records or
passwords, that is a data leak.

## Done so far
- MFA and budget alerts on the account
- Terraform connected using temporary credentials (no stored access keys)
- S3 target bucket created with all public access blocked

## Next
- Misconfigure the bucket on purpose and detect it
- Fix it automatically with Python