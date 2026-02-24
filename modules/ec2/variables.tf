variable "project_name" {}

variable "private_subnet_az1_id" {}
variable "private_subnet_az2_id" {}

variable "alb_security_group_id" {}

variable "vpc_id" {
  type = string
}

variable "region" {
  type = string
}