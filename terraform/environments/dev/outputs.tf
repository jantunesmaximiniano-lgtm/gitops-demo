output "audit_bucket_name" {
  description = "Bucket de auditoria do ambiente dev."
  value       = module.audit_bucket.bucket_name
}
