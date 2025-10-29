####################
# EC2 Module Outputs
####################

output "instance_id" {
  description = "EC2 instance ID"
  value       = module.ec2.id
}
