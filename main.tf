###############################################################################
# aws-lz-aft — AWS Control Tower Account Factory for Terraform (AFT)
###############################################################################
# This stack deploys the AFT infrastructure into your AWS org.
# Apply ONCE from the management account using admin credentials.
#
# Prerequisites:
#   1. AWS Control Tower enabled in ct_management_account_id
#   2. Dedicated AFT management account created (aft_management_account_id)
#   3. Log Archive + Audit accounts provisioned by Control Tower
#   4. GitHub repos created under tf-landingzone org (see below)
#   5. GitHub connection configured in CodeStar (for CodePipeline → GitHub)
#
# Apply order:
#   terraform init
#   terraform plan
#   terraform apply   ← deploys ~15 Lambda + CodePipeline + DynamoDB + SQS
###############################################################################

terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # After 00-bootstrap in aws-lz-platform creates the state bucket, use:
  # backend "s3" {
  #   bucket         = "acme-lz-terraform-state"
  #   key            = "aft/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "acme-lz-terraform-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.ct_home_region
}

###############################################################################
# AFT Module — v1.20.0 (latest as of April 2026)
###############################################################################
module "aft" {
  source = "github.com/aws-ia/terraform-aws-control_tower_account_factory?ref=1.20.0"

  # ── Core account IDs (REQUIRED — fill in terraform.tfvars) ─────────────────
  ct_management_account_id    = var.ct_management_account_id
  log_archive_account_id      = var.log_archive_account_id
  audit_account_id            = var.audit_account_id
  aft_management_account_id   = var.aft_management_account_id

  # ── Regions ─────────────────────────────────────────────────────────────────
  ct_home_region              = var.ct_home_region
  tf_backend_secondary_region = var.tf_backend_secondary_region

  # ── VCS — GitHub ─────────────────────────────────────────────────────────────
  vcs_provider = "github"

  # ── 4 required AFT repos (under tf-landingzone org) ─────────────────────────
  account_request_repo_name                     = "tf-landingzone/aft-account-request"
  account_request_repo_branch                   = "main"

  account_customizations_repo_name              = "tf-landingzone/aft-account-customizations"
  account_customizations_repo_branch            = "main"

  global_customizations_repo_name               = "tf-landingzone/aft-global-customizations"
  global_customizations_repo_branch             = "main"

  account_provisioning_customizations_repo_name = "tf-landingzone/aft-account-provisioning-customizations"
  account_provisioning_customizations_repo_branch = "main"

  # ── Optional features ────────────────────────────────────────────────────────
  aft_feature_cloudtrail_data_events      = true   # S3 + Lambda data events in CloudTrail
  aft_feature_enterprise_support          = false  # set true if AWS Enterprise Support
  aft_feature_delete_default_vpcs_enabled = true   # delete default VPC in every new account

  # ── Terraform version for AFT CodeBuild pipelines ───────────────────────────
  aft_framework_repo_git_ref         = "main"
  terraform_version                  = "1.9.5"
  terraform_distribution             = "oss"  # "oss" = open-source | "tfc" = Terraform Cloud
}
