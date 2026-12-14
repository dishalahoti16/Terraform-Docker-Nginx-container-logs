# Infrastructure as Code (IaC) with Terraform & Docker

End-to-end Infrastructure as Code (IaC) project demonstrating how to provision an AWS EC2 instance (`ap-south-1`) using Terraform and deploy a containerized Nginx web server using the Terraform Docker provider (`kreuzwerker/docker`), complete with lifecycle execution logs and state snapshots.

---

## System Architecture Diagram

```mermaid
flowchart LR
    subgraph Local["Local Environment (VS Code / PowerShell)"]
        EC2TF["ec2.tf<br/>(AWS Provider)"]
    end

    subgraph AWS["AWS Cloud (ap-south-1 Mumbai)"]
        subgraph EC2["Amazon Linux 2023 EC2 (c7i-flex.large)"]
            MAINTF["main.tf<br/>(kreuzwerker/docker Provider)"]
            DOCKER["Docker Engine"]
            NGINX["Container: terraform-nginx-demo<br/>Image: nginx:latest<br/>Port: 8080 -> 80"]
            LOGS["execution_logs.txt<br/>(init, plan, apply, state, destroy)"]
        end
    end

    EC2TF -->|"terraform apply"| EC2
    MAINTF -->|"terraform apply"| DOCKER
    DOCKER -->|"Runs"| NGINX
    MAINTF -.->|"Captures Output"| LOGS
```

---

## Terraform Lifecycle Workflow

```mermaid
flowchart TD
    A["1. Provision AWS EC2<br/>(ec2.tf)"] --> B["2. SSH into EC2 & Install<br/>Docker + Terraform"]
    B --> C["3. terraform init<br/>(Download kreuzwerker/docker)"]
    C --> D["4. terraform plan<br/>(Preview 2 resources to add)"]
    D --> E["5. terraform apply<br/>(Pull nginx:latest & start container)"]
    E --> F["6. Verify Deployment<br/>(curl -I http://localhost:8080 -> 200 OK)"]
    F --> G["7. Inspect & Teardown<br/>(terraform state list & terraform destroy)"]
```

---

## Repository Structure

| File | Description |
| :--- | :--- |
| `ec2.tf` | Provisions the Amazon Linux 2023 EC2 instance (`c7i-flex.large`) in AWS Mumbai (`ap-south-1`). |
| `main.tf` | Configures the `kreuzwerker/docker` provider to pull `nginx:latest` and run `terraform-nginx-demo` on host port `8080`. |
| `execution_logs.txt` | Complete CLI logs capturing `init`, `plan`, `apply`, `curl` HTTP `200 OK` check, `state list`, and `destroy`. |
| `terraform.tfstate` | Terraform state file for the AWS EC2 provisioning configuration. |
| `docker-terraform.tfstate` | Terraform state snapshot for the Docker image and Nginx container resources. |
| `.terraform.lock.hcl` | Dependency lock file pinning exact provider versions. |
| `.gitignore` | Excludes `.terraform/` plugin binaries and sensitive `.pem` private keys from version control. |

---

## Commands Executed

### Phase 1: AWS EC2 Provisioning (Local)
```bash
terraform init
terraform plan
terraform apply -auto-approve
```

### Phase 2: Docker Nginx Deployment & Lifecycle Logs (EC2)
```bash
terraform init | tee execution_logs.txt
terraform validate | tee -a execution_logs.txt
terraform plan | tee -a execution_logs.txt
terraform apply -auto-approve | tee -a execution_logs.txt
curl -I http://localhost:8080 | tee -a execution_logs.txt
terraform state list | tee -a execution_logs.txt
terraform destroy -auto-approve | tee -a execution_logs.txt
```
