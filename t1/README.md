# SMDC Nature (Staging) — Terraform Stack

Infrastructure-as-Code (IaC) for a WordPress-style web workload fronted by **Amazon CloudFront** and **ALB**, backed by **EC2**, with **S3** for static assets and strict tagging via AWS provider default tags.

This README is generated directly from the provided Terraform configuration and assumes you’re using local modules in `./acm`, `./alb`, `./cloudfront`, `./ec2`, `./s3`, and `./security_group`.

---

## What This Deploys

- **Provider & Backend**
  - AWS provider with **default mandatory tags** (aligned to ITSS policy).
  - Remote state in **S3** (bucket/key explicitly set in the code).

- **Certificates (ACM)**
  - Regional ACM (for ALB) in `${var.aws_region}`.
  - ACM in **us-east-1** (for CloudFront).

- **Networking & Security**
  - **ALB** (public) with HTTP→HTTPS redirect, TLS 1.2/1.3 policy, and 404 fixed response default.
  - **Security Groups** for ALB and EC2.
  - **Custom header** enforcement from CloudFront to ALB via **SSM Parameter Store** (`/${var.env_name}/smdc-nature/cf_secret_header`).

- **Compute**
  - **EC2 instance** (app server) with gp3 root volume and IAM instance profile.

- **Content Delivery**
  - **CloudFront** with 2 origins:
    - `alb_origin` (default behavior, forwards custom header to ALB)
    - `s3_origin_smdc` for `/app/uploads/*` (static assets)
  - Optional **WAF** integration (ARN variable).
  - Viewer cert via `var.acm_cert_arn`.

- **Storage**
  - **S3 bucket** for site assets (module `static_bucket`).
  - Separate **lifecycle configuration** resource targeting a bucket named `staging.smdc.com` (ensure this matches your actual bucket).

- **Outputs**
  - `alb_sg_id` (from the ALB SG module).

---

## High-Level Architecture

```
User ─▶ CloudFront (Aliases: staging.smdcnature.com, *.staging.smdcnature.com)
          │
          ├─ Default behavior → Origin: ALB
          │      ↳ Custom header: smdcweb-xx = <SSM secret>
          │      ↳ ALB HTTPS listener rules:
          │            - Host header: staging.smdcnature.com
          │            - Optional path pattern: /wp/*
          │            - Requires HTTP header smdcweb-xx
          │
          └─ /app/uploads/* → Origin: S3 (private via OAI)
```

---

## Prerequisites

- **Terraform CLI**: v1.4+ (v1.6+ recommended)  
- **AWS Provider**: `hashicorp/aws` **>= 6.0.0**  
- **AWS credentials** with permissions to manage:
  - ACM (regional & us-east-1), ALB/ELBv2, CloudFront, EC2, IAM (Instance Profile), S3, SSM Parameter Store, VPC (read for VPC/Subnets), WAF (optional)
- **Remote state** S3 bucket: `smdc-website-nonprod-tfstate` (already exists)
- **SSM Parameter** at `/${var.env_name}/smdc-nature/cf_secret_header` containing a strong shared secret
- **VPC & Subnets**: existing, with IDs passed via variables
- **DNS**: Ability to map `staging.smdcnature.com` to the CloudFront distribution (typically an alias/CNAME in Route 53 or your DNS)

> ⚠️ **Note**: The standalone lifecycle resource references bucket `staging.smdc.com`. Either change it to `var.smdcwebsite_bucket_name` or ensure the bucket name matches your environment.

---

## Repository Layout (Expected)

```
.
├─ main.tf                      # (the provided config)
├─ acm/                         # local module for ACM
├─ alb/                         # local module for ALB
├─ cloudfront/                  # local module for CloudFront
├─ ec2/                         # local module for EC2 instance
├─ s3/                          # local module for S3 buckets
├─ security_group/              # local module for SGs
└─ templates/                   # optional policy templates (commented in code)
```

---

## Backend & Provider

**Backend (S3)**
```hcl
backend "s3" {
  bucket = "smdc-website-nonprod-tfstate"
  key    = "tfstate-smdc-nature-iac"
  region = "ap-southeast-1"
}
```

**Provider (AWS)**
- Requires `>= 6.0.0` of the AWS provider.
- Enforces default tags on all resources:
  - `Main-BU`, `Sub-BU`, `CompanyShortName`, `DepartmentName`,
    `ApplicationName`, `Environment`, `Owner`, `Terraform`, `map-migrated`

> **Default Tags** are set in the provider's `default_tags` block so they apply to every supported resource created by Terraform in this config.

---

## Variables

### Core / Environment
| Variable | Description | Example |
|---|---|---|
| `aws_region` | AWS region for regional resources | `"ap-southeast-1"` |
| `env_name` | Environment name slug | `"staging"` |
| `project_alias` | Short project code | `"smdc-nature"` |

### Networking
| Variable | Description | Example |
|---|---|---|
| `vpcid` | VPC ID | `"vpc-0123456789abcdef0"` |
| `vpc_private_subnet_names` | List of private subnet IDs/names used by EC2 module | `["subnet-aaa", "subnet-bbb"]` |
| `vpc_public_subnet_names` | List of public subnet IDs/names used by ALB | `["subnet-ccc", "subnet-ddd"]` |
| `vpc_cidr` | VPC CIDR for SG egress rule | `"10.0.0.0/16"` |

### TLS / Certificates
| Variable | Description | Example |
|---|---|---|
| `alb_cert` | ACM cert ARN for the ALB HTTPS listener (regional) | `"arn:aws:acm:ap-southeast-1:...:certificate/..."` |
| `acm_cert_arn` | ACM cert ARN for CloudFront (must be **us-east-1**) | `"arn:aws:acm:us-east-1:...:certificate/..."` |

### CloudFront / WAF
| Variable | Description | Example |
|---|---|---|
| `cf_alias_list` | CloudFront alternate domain names | `["staging.smdcnature.com"]` |
| `cf_signatures_alias_list` | (Unused in snippet; reserved) | `[]` |
| `cf_waf_arn` | (Optional) WAFv2 web ACL ARN for CF | `"arn:aws:wafv2:us-east-1:.../webacl/..."` |

### Security / SG
| Variable | Description | Example |
|---|---|---|
| `guacamole_ip` | CIDR allowed to SSH (e.g., bastion) | `"1.2.3.4/32"` |
| `rds_sg` | (Optional) RDS SG ID to allow 3306 (currently not used) | `"sg-0123456789abcdef0"` |

### S3 / Buckets
| Variable | Description | Example |
|---|---|---|
| `smdcwebsite_bucket_name` | S3 bucket for static assets | `"staging.smdcnature.com"` |
| *(commented options)* | Bucket policy templates, CloudTrail logging configs | — |

### EC2
| Variable | Description | Example |
|---|---|---|
| `smdc_wp_server_ami` | AMI ID for the app instance | `"ami-0abc..."` |
| `smdc_wp_server_instance_type` | EC2 instance type | `"t3.large"` |
| `smdc_wp_server_root_volume_size` | Root volume size (GiB) | `50` |
| `iam_instance_profile` | Instance profile name (module expects an existing one) | `"smdc-nature-ec2-role-staging"` |
| `privatesubnetidlist` | (Module-specific; if required) | `["subnet-aaa"]` |
| `smdc_nature_instance_id` | Target instance ID for ALB TG registration | `"i-0123456789abcdef0"` |

### Tagging (Mandatory)
| Variable | Description |
|---|---|
| `tag_main_bu` | Main Business Unit |
| `tag_sub_bu` | Sub Business Unit |
| `tag_company_shortname` | Company short name |
| `tag_dept_name` | Department name |
| `tag_app_name` | Application name |
| `tag_environment` | Environment |
| `tag_owner` | Owner contact |
| `tag_schedule_value` | Scheduler tag value |
| `tag_backup_value` | Backup tag value |

---

## Example `terraform.tfvars`

```hcl
aws_region              = "ap-southeast-1"
env_name                = "staging"
project_alias           = "smdc-nature"

vpcid                   = "vpc-0123456789abcdef0"
vpc_cidr                = "10.143.0.0/16"
vpc_public_subnet_names = ["subnet-11111111", "subnet-22222222"]
vpc_private_subnet_names= ["subnet-33333333", "subnet-44444444"]

# TLS / ACM
alb_cert     = "arn:aws:acm:ap-southeast-1:123456789012:certificate/aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee"
acm_cert_arn = "arn:aws:acm:us-east-1:123456789012:certificate/ffffffff-1111-2222-3333-444444444444"

# CloudFront
cf_alias_list = ["staging.smdcnature.com"]
cf_waf_arn    = null  # or your WAF ARN

# SSM header for CF→ALB
# Ensure you created: /staging/smdc-nature/cf_secret_header in SSM Parameter Store
guacamole_ip = "203.0.113.10/32"

# EC2
smdc_nature_instance_id        = "i-0abcdef1234567890"
smdc_wp_server_ami             = "ami-0abc123def4567890"
smdc_wp_server_instance_type   = "t3.large"
smdc_wp_server_root_volume_size= 50
iam_instance_profile           = "smdc-nature-ec2-role-staging"

# S3
smdcwebsite_bucket_name = "staging.smdcnature.com"

# Tags (mandatory)
tag_main_bu          = "SMDC"
tag_sub_bu           = "Web"
tag_company_shortname= "SMI"
tag_dept_name        = "ITSS"
tag_app_name         = "SMDC Nature"
tag_environment      = "staging"
tag_owner            = "owner@example.com"
tag_schedule_value   = "office-hours"
tag_backup_value     = "daily"
```

---

## Usage

```bash
# 1) Initialize
terraform init

# 2) Validate
terraform validate

# 3) Preview changes
terraform plan -var-file="terraform.tfvars"

# 4) Apply
terraform apply -var-file="terraform.tfvars" -auto-approve

# 5) Destroy (when needed)
terraform destroy -var-file="terraform.tfvars"
```

**State backend:** already declared in the code (S3). Make sure the bucket exists and is reachable from your account/role.

**Optionally add state locking (recommended for teams):**
```hcl
# In a separate Terraform stack:
resource "aws_dynamodb_table" "tf_lock" {
  name         = "terraform-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute { name = "LockID"; type = "S" }
}
```
Then add `dynamodb_table = "terraform-locks"` in the S3 backend block.

---

## Creating the SSM Parameter (CF → ALB Custom Header)

The ALB listener rules expect CloudFront to send a custom header named `smdcweb-xx` whose value is read from SSM Parameter Store at `/${var.env_name}/smdc-nature/cf_secret_header`.

Example with AWS CLI (use **us-east-1** or your regional SSM as needed):
```bash
aws ssm put-parameter   --name "/staging/smdc-nature/cf_secret_header"   --type "SecureString"   --value "<your-random-shared-secret>"   --overwrite   --region ap-southeast-1
```

Rotate this secret periodically and re-deploy if your modules read it at plan/apply time.

---

## Important Behaviors & Gotchas

- **ALB Listener Rules:** Requests must include the **custom header** `smdcweb-xx` (set by CloudFront via `custom_header`) and match the **host header** `staging.smdcnature.com` to be forwarded to the target group. Others receive the fixed 404 response.
- **Certificate Regions:**
  - **ALB** uses a **regional** ACM cert in `${var.aws_region}`.
  - **CloudFront** requires a **us-east-1** ACM cert.
- **Bucket Name Mismatch:** `aws_s3_bucket_lifecycle_configuration.assets_bucket_lifecycle` sets `bucket = "staging.smdc.com"`. Align this to `var.smdcwebsite_bucket_name` or your actual bucket name to avoid errors.
- **WAF (optional):** Pass `cf_waf_arn` to attach a WAFv2 web ACL to CloudFront.
- **Access Logs:** ALB and S3 logging buckets are present as **commented examples**—uncomment and supply policies if you need them.

---

## Outputs

| Output | Description |
|---|---|
| `alb_sg_id` | Security Group ID created for the ALB |

> Consider extending module outputs (e.g., ALB DNS name, CloudFront domain/ID, S3 bucket name) for easier integration and CI/CD visibility.

---

## Troubleshooting

- **No routing to targets (ALB 404):**
  - Confirm CloudFront is sending the `smdcweb-xx` header (value from SSM).
  - Verify ALB listener rules: host header `staging.smdcnature.com` and (for one rule) path `/wp/*`.
- **Certificate mismatch:**
  - Ensure `alb_cert` is **regional** in `${var.aws_region}`.
  - Ensure `acm_cert_arn` is in **us-east-1** for CloudFront.
- **S3 lifecycle error:**
  - Align `assets_bucket_lifecycle.bucket` with your actual bucket name (or parameterize it).
- **Target registration:**
  - Make sure `smdc_nature_instance_id` is correct and instance is in the same VPC/subnets as the ALB target group expects.

---

## Security Considerations

- Use **SecureString** for SSM parameters and restrict access with IAM.
- Limit SG ingress to necessary CIDRs; prefer bastion/SSM Session Manager for SSH.
- Enforce TLS policies (already set to a modern policy for ALB and CF).
- Apply least-privilege IAM policies to Terraform roles and instance profiles.
- Consider enabling:
  - **CloudFront WAF** (managed rules + custom rules)
  - **S3 access logs** and **ALB access logs**
  - **CloudTrail** write-only logs for the assets bucket

---

## Roadmap / TODOs

- Parameterize the lifecycle config bucket name.
- Enable ALB & S3 access logging with proper bucket policies (commented examples in code).
- Add DynamoDB state lock table for Terraform backend (recommended for team workflows).
- Expose additional helpful outputs (CF domain, ALB DNS, bucket names).
- Optionally enable CloudTrail write-only logs for the assets bucket (commented in code).

---

## License

Internal use. Adapt per your organization’s standards.
