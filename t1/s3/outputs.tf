#################
#  S3
#################

output "s3_bucket_name" {
  description = "The name of the bucket."
  value       = aws_s3_bucket.bucket.id
}

output "s3_bucket_arn" {
  description = "The ARN of the bucket. Will be of format `arn:aws:s3:::bucketname`"
  value       = aws_s3_bucket.bucket.arn
}

output "s3_domain_name" {
  description = "The bucket domain name. Will be of format `bucketname.s3.amazonaws.com`"
  value       = aws_s3_bucket.bucket.bucket_domain_name
}