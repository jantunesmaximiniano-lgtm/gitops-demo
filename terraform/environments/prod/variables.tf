variable "aws_region" {
  description = "Região AWS do ambiente."
  type        = string
  default     = "us-east-1"
}

variable "audit_bucket_name" {
  description = "Substitua pelo nome globalmente único do bucket antes do uso."
  type        = string
  default     = "gitops-starter-prod-change-me"
}
