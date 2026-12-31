# Secure Ingestion Layer

A hardened S3 landing bucket for untrusted inbound data, deployed with Terraform to `us-east-2`.

## Security controls

| Control | What it does |
|---|---|
| Block Public Access | All four settings enabled |
| TLS only | Bucket policy denies requests made without HTTPS |
| Explicit encryption | Uploads must request SSE-KMS or they are denied |
| Account boundary | Denies principals from outside this AWS account |
| Versioning | Keeps earlier versions of overwritten or deleted objects |
| Lifecycle | Expires old versions after 30 days and aborts stalled multipart uploads after 7 |
| Ownership | ACLs disabled (`BucketOwnerEnforced`) |

## Verification

| Test | Result |
|---|---|
| Upload without an encryption header | `AccessDenied` (explicit deny) |
| Upload with `--sse aws:kms` | Succeeded |

## Deploy

Create a `terraform.tfvars` file (ignored by Git):

```hcl
allowed_principal_arns = ["arn:aws:iam::<ACCOUNT_ID>:role/<ROLE_NAME>"]
```

Then run:

```bash
terraform init
terraform plan
terraform apply
```

## Design decisions and limitations

- Uses the AWS-managed `aws/s3` KMS key to avoid the cost of a customer-managed key.
- The allow statement does not restrict other identities in the same account that already have S3 permissions through IAM.
- The account boundary also blocks AWS service principals, such as log delivery, from writing to the bucket.