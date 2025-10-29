##################
#      ALB
##################

variable "env" {
  description = "Value for the Environment (e.g. prod, staging, uat, develop)"
  type        = string
  default     = "develop"
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
  default     = null
}

variable "project_name" {
  description = "Name of the project that will be associated with the load balancer name"
  type        = string
  default     = ""
}

variable "alb_name" {
  description = "Name that uniquely identifies the load balancer. This will be associated with the load balancer name with the format: <project_name>-<alb_name>-<env>"
  type        = string
  default     = ""
}

variable "alb_internal" {
  description = "Boolean determining if the load balancer is internal or externally facing."
  type        = bool
  default     = false
}

variable "security_group_list" {
  description = "List of security groups to be associated to the load balancer"
  type        = list(string)
  default     = []
}

variable "subnet_list" {
  description = "The list of subnet names to be associated to the load balancer"
  type        = list(string)
  default     = []
}

variable "waf_arn" {
  description = "WAF ARN"
  type        = string
  default     = null
}

# The following variables are for access logs. Disabled by default

variable "access_logs_enabled" {
  description = "Specifies whether to enable or disable the access logs. Defaults to disabled"
  type        = bool
  default     = false
}

variable "access_logs_bucket_name" {
  description = "Name of the s3 bucket where to store the access logs"
  type        = string
  default     = null
}

variable "access_logs_prefix" {
  description = "The prefix inside the s3 bucket to store the access logs"
  type        = string
  default     = null
}

# The following variables are for listeners

variable "http_tcp_listeners" {
  description = "A list of maps describing the HTTP listeners or TCP ports for this ALB. Required key/values: port, protocol. Optional key/values: target_group_index (defaults to http_tcp_listeners[count.index])"
  type        = any
  default     = []
}

variable "http_tcp_listener_rules" {
  description = "A list of maps describing the Listener Rules for this ALB. Required key/values: actions, conditions. Optional key/values: priority, http_tcp_listener_index (default to http_tcp_listeners[count.index])"
  type        = any
  default     = []
}

variable "https_listeners" {
  description = "A list of maps describing the HTTPS listeners for this ALB. Required key/values: port, certificate_arn. Optional key/values: ssl_policy (defaults to ELBSecurityPolicy-2016-08), target_group_index (defaults to https_listeners[count.index])"
  type        = any
  default     = []
}

variable "https_listener_rules" {
  description = "A list of maps describing the Listener Rules for this ALB. Required key/values: actions, conditions. Optional key/values: priority, https_listener_index (default to https_listeners[count.index])"
  type        = any
  default     = []
}

# The following variable is for target group

variable "target_groups" {
  description = "A list of maps containing key/value pairs that define the target groups to be created. Order of these maps is important and the index of these are to be referenced in listener definitions. Required key/values: name, backend_protocol, backend_port"
  type        = any
  default     = []
}
