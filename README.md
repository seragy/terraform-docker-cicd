# Terraform + Docker infrastructure validation

Assignment 1 Option 4; Assignment 2 Option A. Nginx (`web`) and Alpine (`test-client`) share one Terraform-managed network. Alpine tests Nginx by container name. A read-only bind mount supplies the custom page. Automated release checks catch failed deployments before promotion.

## Run locally

Install Terraform 1.14.x, Git and Docker; start the Docker engine. On macOS with Docker Desktop, point Terraform at its socket:

```sh
export DOCKER_HOST="unix://$HOME/.docker/run/docker.sock"
```

From this repository (ports 8080 and container names `web` / `test-client` must be free):

```sh
terraform version
docker version
docker ps
./scripts/build.sh
terraform init
terraform fmt
terraform validate
terraform plan -out=deploy.tfplan
terraform apply deploy.tfplan
docker ps
docker network inspect iac-validation
./test.sh
terraform plan -detailed-exitcode  # No changes; exit 0
terraform destroy
```

Commit `.terraform.lock.hcl`; do not commit state or plans. After initial setup, `./scripts/lifecycle.sh` automates the full sequence, saves terminal evidence under `evidence/`, and destroys infrastructure on exit. It also verifies the test rejects a deliberately wrong release marker. Images remain cached locally.

## GitHub Actions

`.github/workflows/pipeline.yml` runs on push, pull request and manual dispatch. It builds the custom Nginx image, deploys both containers with Terraform, tests HTTP and the mount, checks for no changes, then always attempts destroy. Logs are uploaded as the `verification-evidence` artifact.

Deployment uses Docker **on the GitHub-hosted Ubuntu runner**, through its local Unix socket. It does not deploy to the developer's laptop. No AWS account, registry credentials, secrets or self-hosted runner are needed. The environment is temporary and exists only during the job. State remains local to that job; cleanup runs before the runner is discarded. Open the Actions run to download evidence for Canvas. Private repositories require granting the instructor access.
