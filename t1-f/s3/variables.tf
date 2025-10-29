#################
#  S3
#################

variable "bucket_name" {
  description = "Uniquely identifies the bucket"
  type        = string
  default     = null
}

variable "bucket_policy_data_src" {
  description = "Bucket policy data in text format"
  type        = string
  default     = null 
}

variable "acl" {
  description = <<EOF
      The canned ACL to apply to the bucket
      The following values are allowed:
      private                   : Owner gets FULL_CONTROL. No one else has access rights
      public-read               : Owner gets FULL_CONTROL. The AllUsers group gets READ access
      public-read-write         : Owner gets FULL_CONTROL. The AllUsers group gets READ and WRITE access.
                                  Granting this on a bucket is generally not recommended
      aws-exec-read             : Owner gets FULL_CONTROL. Amazon EC2 gets READ access to GET an Amazon Machine Image (AMI) bundle from Amazon S3
      authenticated-read        : Owner gets FULL_CONTROL. The AuthenticatedUsers group gets READ access
      bucket-owner-read         : Object owner gets FULL_CONTROL. Bucket owner gets READ access. If you specify this canned ACL when creating a bucket,
                                  Amazon S3 ignores it
      bucket-owner-full-control : Both the object owner and the bucket owner get FULL_CONTROL over the object
                                  If you specify this canned ACL when creating a bucket, Amazon S3 ignores it
      log-delivery-write        : The LogDelivery group gets WRITE and READ_ACP permissions on the bucket
  EOF
  type        = string
  default     = "private"
}

variable "enable_acl" {
  type = bool
  default = true
}

variable "bucket_ownership" {
  description = "Object ownership. Valid values: BucketOwnerPreferred, ObjectWriter or BucketOwnerEnforced"
  type        = string
  default     = "ObjectWriter"
}

variable "versioning" {
  description = <<EOF
        The versioning state of the bucket. Allowed values: `Enabled`, `Suspended`, `Disabled`.
        `Disabled` should only be used when creating or importing resources that correspond to unversioned S3 buckets.
    EOF
   type = string
   default = "Suspended"
}

variable "log_enabled" {
  description = "Specifies whether to enable server access logging or not"
  type        = bool 
  default     = false
}

variable "log_bucket" {
  description = "Specifcy the name of the bucket that will store the logs when log_enabled is true. The bucket must already be created."
  type        = string
  default     = null 
}

variable "log_prefix" {
  description = "The prefix for all log object keys"
  type        = string
  default     = "bucket_log/"
}

variable "block_public_acls" {
  description = "Specifies whether to block public acls"
  type        = bool
  default     = true
}

variable "block_public_policy" {
  description = "Specifies whether to block public policy"
  type        = bool
  default     = true
}

variable "ignore_public_acls" {
  description = "Specifies whether to ignore public acls"
  type        = bool
  default     = true
}

variable "restrict_public_buckets" {
  description = "Specifies whether to restrict public buckets"
  type        = bool
  default     = true
}

variable "enable_retention" {
  description = "Specifies whether to enable bucket retention"
  type        = bool
  default     = false
}

variable "retention_in_days" {
  description = "Specifies number of days for bucket retention"
  type        = number
  default     = 30
}

variable "enable_cloudtrail" {
  description = "Specifies whether to enable server access logging or not"
  type        = bool 
  default     = false
}

variable "cloudtrail_read_write_type" {
  description = "Type of events to log. Valid values are ReadOnly, WriteOnly, All. Default value is All."
  type        = string
  default     = "All" 
}

variable "cloudtrail_log_bucket" {
  description = "Specifcy the name of the bucket that will store the cloudtrail logs when enable_cloudtrail is true. The bucket must already be created."
  type        = string
  default     = null 
}

variable "cloudtrail_log_prefix" {
  description = "The prefix for all cloudtrail log object keys"
  type        = string
  default     = "bucket_log/"
}

variable "enable_graylog" {
  description = "Specifies whether to enable graylog integration or not"
  type        = bool 
  default     = false
}

variable "graylog_queue_arn" {
  description = "ARN of SQS Queue for Graylog"
  type        = string 
  default     = null
}