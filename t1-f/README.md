# SMDC Nature — S3 Bucket + CloudFront WAF (High‑Level)

This module provides a **secure S3 bucket** for site assets/logs and an **optional CloudFront‑scope WAF** to protect the edge. It focuses on **private-by-default storage**, **observability**, and **defense-in-depth** while keeping knobs simple.

---

## What It Provisions (at a glance)

### S3 (core)
- A single **S3 bucket** (`bucket_name`) with:
  - **Public access blocked** (all 4 PAB flags)
  - **Encryption at rest** (SSE‑S3/AES256)
  - **Versioning** (Enabled/Suspended via `versioning`)
  - **Ownership controls** (`BucketOwnerEnforced` recommended; avoids ACL errors)
  - Optional **server access logging** to a target bucket/prefix
  - Optional **lifecycle retention** (expire after `retention_in_days`)
  - Optional **CloudTrail data events** for object‑level reads/writes
  - Optional **S3→SQS notifications** (e.g., to a Graylog queue on object create)
- **Note:** `force_destroy = true` is set for the bucket. Destroying the stack will delete **all objects**.

### CloudFront WAF (optional)
- Built in **us‑east‑1** (CloudFront global scope) via a provider alias.
- **Web ACL** with:
  - Default **block** action
  - **IP blocklist** and **IP allowlist**
  - **Rate limiting** (per‑IP)
  - **AWS managed rule groups** (IP reputation, anonymous IP, common, known bad inputs, Linux, SQLi, PHP)
  - **Custom label‑based block rules** with **URI path exceptions** (to avoid false positives)
  - Optional **WAF logging** to an S3 logs bucket
- Attach to your distribution using the WebACL ARN (e.g., `web_acl_id` input in your CloudFront module).

---

## How It Fits Together

```
Users → CloudFront ─(WAF evaluated)─► S3 origin (private)
                       │
                       └─► WAF logs (optional) → S3 logs bucket

S3 bucket (assets/logs)
  ├─ access logging (optional) → target log bucket/prefix
  ├─ lifecycle retention (optional)
  ├─ CloudTrail data events (optional) → central CT logs bucket
  └─ S3 → SQS event notifications (optional) → Graylog queue
```

---

## Key Defaults & Choices

- **Private first**: PAB flags on; use CloudFront for public delivery.
- **Encryption**: SSE‑S3 by default; upgrade to SSE‑KMS if needed.
- **Ownership controls**: Prefer `BucketOwnerEnforced` to avoid ACL reliance.
- **Observability**: Access logs + WAF logs optional but recommended.
- **Safety switch**: `force_destroy = true` simplifies CI cleanup; disable in prod if risky.

---

## Inputs You’ll Set Most Often

### S3
- `bucket_name`
- Public access block: `block_public_acls`, `block_public_policy`, `ignore_public_acls`, `restrict_public_buckets`
- `versioning` (“Enabled” or “Suspended”)
- `bucket_ownership` (e.g., “BucketOwnerEnforced”)
- Optional: `log_enabled`, `log_bucket`, `log_prefix`
- Optional: `enable_retention`, `retention_in_days`
- Optional (CloudTrail): `enable_cloudtrail`, `cloudtrail_log_bucket`, `cloudtrail_log_prefix`, `cloudtrail_read_write_type`
- Optional (Graylog): `enable_graylog`, `graylog_queue_arn`
- Optional (policy): `bucket_policy_data_src` (pass JSON via `file("...")` in the root module)

### WAF (CloudFront scope)
- `project_alias`, `env_name`
- `waf_ip_whitelisting_list` (IPv4 CIDRs to allow)
- `waf_logging_enabled` (bool)
- An S3 **logs bucket** output for WAF logging (e.g., `module.waf_logs_bucket[0].s3_bucket_arn`)

---

## Minimal Workflow

1) Set the S3 inputs (bucket name, PAB, versioning, ownership).  
2) (Optional) Enable logging/retention/CloudTrail/Graylog based on requirements.  
3) (Optional) Enable WAF, provide allowlist, and point logging at an S3 logs bucket.  
4) Deploy with Terraform (`init`, `plan`, `apply`).  
5) In your **CloudFront** stack, **associate** the WebACL ARN and configure the S3 bucket as a **private origin** (OAC/OAI).

---

## Ops Notes

- **Rate limit & rules**: Tune thresholds and enable/disable managed groups per app behavior.
- **Exceptions**: Keep URI exception lists tight; review periodically.
- **Logging**: Confirm policies on the **target log buckets** allow CloudTrail/WAF writes.
- **Monitoring**: Track WAF metrics and S3 request metrics in CloudWatch; alert on spikes.
- **Lifecycle**: Validate retention against legal/backup requirements before enabling.

---

## What This Module Does *Not* Do

- Create Route 53 records or CloudFront distributions (use your CDN/IaC module).
- Manage KMS keys or replication; upgrade to SSE‑KMS/replication in a separate change.
- Open buckets publicly; the intent is **private access** behind CloudFront.

---

## License

Internal use. Adapt per your organization’s standards.
