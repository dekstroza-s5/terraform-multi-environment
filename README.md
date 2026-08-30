# Terraform Multi-Environment Layout

A practical layout for isolated development, staging, and production states.

Each environment has its own backend key and variable file while reusing the same application module.

```bash
terraform -chdir=environments/dev init -backend-config=backend.hcl.example
terraform -chdir=environments/dev plan -var-file=dev.tfvars
```

Copy the backend example locally and provide a real bucket. State files and credentials are excluded.
