# AWS infrastructure with Terraform, tested locally

Terraform code for the AWS infrastructure behind the [Bonn Access API](https://github.com/ntisarpongfelix33-maker/bonn-access-api). It runs against a free AWS emulator, so no AWS account is needed and nothing costs money.

[![CI](https://github.com/ntisarpongfelix33-maker/aws-terraform-local/actions/workflows/ci.yml/badge.svg)](https://github.com/ntisarpongfelix33-maker/aws-terraform-local/actions/workflows/ci.yml)

**Stack:** Terraform, AWS (VPC, EC2, S3, IAM), GitHub Actions, [MiniStack](https://github.com/ministackorg/ministack) as the emulator

## What it creates

```mermaid
flowchart LR
  User -->|HTTP, port 80| IGW[Internet gateway]
  subgraph VPC
    IGW --> EC2[EC2 server in a public subnet]
  end
  EC2 -->|read only, through an IAM role| S3[(Private S3 bucket)]
```

| File | Contents |
| --- | --- |
| `network.tf` | VPC, public subnet, internet gateway, routes, firewall rules |
| `storage.tf` | Private, encrypted S3 bucket with version history |
| `iam.tf` | Role that lets the server read this one bucket |
| `compute.tf`, `startup.sh.tftpl` | EC2 server and the script it runs on first start |
| `tests/` | Checks that the bucket is private and only port 80 is open |

## Run it

You need [Terraform](https://developer.hashicorp.com/terraform/install) 1.6 or newer and Python.

```bash
pip install ministack
ministack -d            # start the emulator in the background

terraform init
terraform test          # create everything, check it, remove it
terraform apply         # or create it and look around
terraform destroy

ministack --stop
```

## Security choices

- **No SSH port:** administrators connect through AWS Session Manager.
- **No stored keys:** the server gets temporary credentials from its IAM role.
- **Least privilege:** the role can read one bucket, plus what Session Manager needs.
- **IMDSv2 required:** this makes those temporary credentials harder to steal.

## Limits

- **This has only been run against the emulator, not a real AWS account.** The emulator records the server but does not start it, so `startup.sh.tftpl` has not been run.
- One server in one zone is enough for a demo but would go offline if that zone failed.
- Traffic is HTTP only. A production version needs HTTPS, for example through a load balancer.
- State is stored in a local file. A team would use a shared, locked backend.
