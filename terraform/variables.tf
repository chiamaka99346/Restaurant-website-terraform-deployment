variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Name of the SSH key pair"
  type        = string
  default     = "restaurant-website-key"
}

variable "public_key_path" {
  description = "Path to the public SSH key"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "domain_name" {
  description = "Domain name for the website"
  type        = string
  default     = "amakacloud.online"
}

variable "use_route53" {
  description = "Whether to use Route53 for DNS management (set to false if using Namecheap)"
  type        = bool
  default     = false
}
