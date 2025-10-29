####################
# EC2 Module
####################

variable "env" {
  description = "Value for the Environment (e.g. prod, staging, uat, develop)"
  type        = string
  default     = "develop"
}

variable "instance_name" {
  description = "Name that uniquely identifies the ec2. This will be associated with ec2 name with format: <project_name>-<instance_name>-<env>"
  type        = string
  default     = ""
}

variable "instance_profile_name" {
  description = "Name of the IAM instance profile for this ec2"
  type        = string
  default     = ""
}

variable "project_name" {
  description = "Name of the project that will be associated with the instance name"
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "The type of instance to start."
  type        = string
  default     = "t3.micro"
}

variable "private_subnet_list" {
  description = "The list of private subnet names."
  type        = list(string)
  default     = []
}

variable "preferred_subnet" {
  description = "The name of the preferred private subnet where to launch the instance"
  type        = string
  default     = null
}

variable "availability_zone" {
  description = "AZ to start the instance in"
  type        = string
  default     = null
}

variable "security_group_id_list" {
  description = "List of security group ids to associate to the instance"
  type        = list(string)
  default     = []
}

variable "root_volume_type" {
  description = "Root EBS Volume Type"
  type        = string
  default     = "gp3"
}

variable "root_volume_size" {
  description = "Root EBS Volume Size in GB"
  type        = number
  default     = 8
}

variable "ebs_block_devices" {
  type = list(object({
    device_name           = string
    volume_type           = string
    volume_size           = number
    delete_on_termination = bool
    encrypted             = bool
  }))
  default = []
}

variable "ami" {
  description = "ID of AMI to use for the instance"
  type        = string
  default     = ""
}

variable "user_data" {
  description = "The user data to provide when launching the instance"
  type        = string
  default     = null
}

variable "key_name" {
  description = "Key name of the Key Pair to use for the instance. You have to create a keypair first via AWS console and specifcy the key name"
  type        = string
  default     = null
}

variable "disable_api_termination" {
  description = "If true, enables EC2 Instance Termination Protection"
  type        = bool
  default     = false
}

# The following are the mandatory tags

variable "tag_scheduler_value" {
  description = "Value for the Scheduler tag (get allowed values from Cloud Sysops)"
  type        = string
  default     = "running"
}

variable "tag_ec2_backup_value" {
  description = "Value for the backup tag (get allowed values from Cloud Sysops)"
  type        = string
  default     = "no"
}