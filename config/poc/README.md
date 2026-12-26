# Infrastructure configuration

The infrastructure for the project is configured in `config/poc/env.tfvars` file.

In this case the project is hybrid, i.e. it creates its own cloud resources while relying on external resources.

Resources bootstrapped externally:
* resource group: `RG-EUR-WW-POC-DL`
* storage account: `sapocdltf` + `tfstate` container

Commands:
```
az login --use-device-code
az account set --subscription d7d0b744***
```

Manage infra cloud resources:
```
terraform init -var-file=../config/poc/env.tfvars \
  -backend-config=../config/poc/backend.tfvars
terraform plan -var-file=../config/poc/env.tfvars -out=infra.tfplan
terraform apply -input=false -auto-approve infra.tfplan
```

AKS resources like Gateway controller or Cert-manager are managed as terraform resources in terraform/platform:
```
terraform init -var-file=../../config/poc/env.tfvars -backend-config=../../config/poc/backend-platform.tfvars
terraform apply -var-file=../../config/poc/env.tfvars
```

Destroy ALL resources:
```
terraform destroy -var-file=./config/dev/terraform.tfvars
```