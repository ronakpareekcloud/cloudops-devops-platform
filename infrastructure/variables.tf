variable "aws_region" {
  type    = string
  default = "ap-south-1"
}
variable "project_name" {
  type    = string
  default = "cloudops"
}
variable "container_image" {
  type        = string
  description = "Fully qualified container image URI, including tag."
  default     = ""
}
variable "container_port" {
  type    = number
  default = 8080
}
variable "desired_count" {
  type    = number
  default = 1
}
