# Terraform Multi-Environment Layout

Example of isolated development, staging and production states while reusing a common application module.

## Layout

```text
modules/app/             reusable EC2 application module
environments/dev/        one small development instance
environments/stage/      two staging instances
```

Each environment is a separate root module and must use a separate backend key. This prevents a development command from modifying staging state.

## Prerequisites

Terraform 1.7+, AWS credentials through the standard provider chain, approved subnet IDs and a region-specific AMI.

## Validate

```bash
terraform fmt -check -recursive
terraform -chdir=environments/dev init -backend=false
terraform -chdir=environments/dev validate
terraform -chdir=environments/stage init -backend=false
terraform -chdir=environments/stage validate
```

## Backend configuration

Create an untracked `backend.hcl`:

```hcl
bucket         = "company-terraform-state"
key            = "application/dev.tfstate"
region         = "eu-central-1"
encrypt        = true
dynamodb_table = "terraform-locks"
```

Use a different key for every environment.

## Plan

```bash
cp environments/dev/dev.tfvars.example environments/dev/dev.tfvars
terraform -chdir=environments/dev init -backend-config=backend.hcl
terraform -chdir=environments/dev plan -var-file=dev.tfvars -out=tfplan
terraform -chdir=environments/dev show tfplan
```

Review resource replacements, instance count, AMI, subnet placement and tags.

## Promotion model

Changes start in development. After validation, apply the same module revision to staging with environment-specific sizing. Production should use a reviewed tagged module version and its own state, variables and approval process.

## Troubleshooting

- state collision: verify backend bucket and key;
- authentication error: run `aws sts get-caller-identity`;
- AMI missing: check region and image ownership;
- index error: provide at least one subnet;
- unexpected drift: run a refresh-only plan and investigate the external change.

State and credentials are deliberately excluded from Git.
