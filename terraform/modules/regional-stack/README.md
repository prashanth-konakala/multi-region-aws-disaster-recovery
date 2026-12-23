# Module: regional-stack

One region's application stack (VPC, ALB, ECS cluster/service).
Instantiated once per region from `terraform/main.tf` with aliased
providers, so primary and secondary stay identical by construction.
