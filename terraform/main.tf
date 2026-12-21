# Sincerely AWS Infrastructure
# This Terraform configuration sets up the AWS resources required by Sincerely
#
# Resources created:
# - SES Configuration Set (for event tracking)
# - SNS Topic (receives delivery/engagement events from SES)
# - SES Event Destinations (links SES events to SNS)
# - IAM User with SES send permissions
# - SNS Topic Policy (allows SES to publish)
# - SNS Subscription (webhook to your application)
#
# Usage:
#   1. Configure variables in terraform.tfvars
#   2. Run: terraform init
#   3. Run: terraform plan
#   4. Run: terraform apply
#   5. Verify your SES domain/email identity
#   6. Subscribe your webhook endpoint (automatic via SNS)

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = "sincerely"
      ManagedBy = "terraform"
    }
  }
}

# -----------------------------------------------------------------------------
# VARIABLES
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "sincerely"
}

variable "environment" {
  description = "Environment (dev, staging, production)"
  type        = string
  default     = "dev"
}

variable "webhook_url" {
  description = "Your application's webhook URL for receiving SES events (e.g., https://yourapp.com/ses_webhooks)"
  type        = string
}

variable "sender_email" {
  description = "Email address to verify for sending (if not using domain verification)"
  type        = string
  default     = ""
}

variable "sender_domain" {
  description = "Domain to verify for sending emails (recommended for production)"
  type        = string
  default     = ""
}

# -----------------------------------------------------------------------------
# LOCALS
# -----------------------------------------------------------------------------

locals {
  resource_prefix = "${var.project_name}-${var.environment}"
}

# -----------------------------------------------------------------------------
# SES CONFIGURATION SET
# This enables event tracking for all emails sent through Sincerely
# -----------------------------------------------------------------------------

resource "aws_sesv2_configuration_set" "sincerely" {
  configuration_set_name = "${local.resource_prefix}-config"

  delivery_options {
    tls_policy = "REQUIRE"
  }

  reputation_options {
    reputation_metrics_enabled = true
  }

  sending_options {
    sending_enabled = true
  }

  tracking_options {
    # Enable open/click tracking
    # Note: This adds tracking pixels and rewrites links
    custom_redirect_domain = ""
  }

  tags = {
    Name = "${local.resource_prefix}-config"
  }
}

# -----------------------------------------------------------------------------
# SNS TOPIC
# Receives all SES events and forwards to your webhook
# -----------------------------------------------------------------------------

resource "aws_sns_topic" "ses_events" {
  name = "${local.resource_prefix}-ses-events"

  tags = {
    Name = "${local.resource_prefix}-ses-events"
  }
}

# Allow SES to publish to SNS
resource "aws_sns_topic_policy" "ses_events" {
  arn = aws_sns_topic.ses_events.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowSESPublish"
        Effect = "Allow"
        Principal = {
          Service = "ses.amazonaws.com"
        }
        Action   = "sns:Publish"
        Resource = aws_sns_topic.ses_events.arn
        Condition = {
          StringEquals = {
            "AWS:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })
}

# Subscribe webhook endpoint to SNS topic
resource "aws_sns_topic_subscription" "webhook" {
  topic_arn = aws_sns_topic.ses_events.arn
  protocol  = "https"
  endpoint  = var.webhook_url

  # Important: Your endpoint must handle SNS subscription confirmation
  # Sincerely's AwsSesEvents mixin handles this automatically
  endpoint_auto_confirms = false

  # Deliver raw SES event JSON (not wrapped in SNS envelope)
  raw_message_delivery = false
}

# -----------------------------------------------------------------------------
# SES EVENT DESTINATIONS
# Route SES events to SNS topic
# -----------------------------------------------------------------------------

# Delivery events (sent, bounced, complained, delayed)
resource "aws_sesv2_configuration_set_event_destination" "delivery_events" {
  configuration_set_name = aws_sesv2_configuration_set.sincerely.configuration_set_name
  event_destination_name = "delivery-events"

  event_destination {
    enabled = true

    matching_event_types = [
      "SEND",
      "DELIVERY",
      "BOUNCE",
      "COMPLAINT",
      "DELIVERY_DELAY",
      "REJECT"
    ]

    sns_destination {
      topic_arn = aws_sns_topic.ses_events.arn
    }
  }
}

# Engagement events (opens, clicks)
resource "aws_sesv2_configuration_set_event_destination" "engagement_events" {
  configuration_set_name = aws_sesv2_configuration_set.sincerely.configuration_set_name
  event_destination_name = "engagement-events"

  event_destination {
    enabled = true

    matching_event_types = [
      "OPEN",
      "CLICK"
    ]

    sns_destination {
      topic_arn = aws_sns_topic.ses_events.arn
    }
  }
}

# -----------------------------------------------------------------------------
# IAM USER FOR SES API ACCESS
# Create a dedicated user for Sincerely to send emails
# -----------------------------------------------------------------------------

resource "aws_iam_user" "sincerely" {
  name = "${local.resource_prefix}-sender"
  path = "/sincerely/"

  tags = {
    Name = "${local.resource_prefix}-sender"
  }
}

resource "aws_iam_user_policy" "sincerely_ses" {
  name = "ses-send-email"
  user = aws_iam_user.sincerely.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowSendEmail"
        Effect = "Allow"
        Action = [
          "ses:SendEmail",
          "ses:SendRawEmail"
        ]
        Resource = "*"
        # For tighter security, restrict to specific identities:
        # Resource = "arn:aws:ses:${var.aws_region}:${data.aws_caller_identity.current.account_id}:identity/*"
      },
      {
        Sid    = "AllowEmailVerification"
        Effect = "Allow"
        Action = [
          "ses:VerifyEmailIdentity",
          "ses:GetIdentityVerificationAttributes"
        ]
        Resource = "*"
      }
    ]
  })
}

# Create access keys for the IAM user
resource "aws_iam_access_key" "sincerely" {
  user = aws_iam_user.sincerely.name
}

# -----------------------------------------------------------------------------
# OPTIONAL: EMAIL IDENTITY VERIFICATION
# Uncomment to verify a specific email address for sending
# -----------------------------------------------------------------------------

resource "aws_sesv2_email_identity" "sender" {
  count = var.sender_email != "" ? 1 : 0

  email_identity = var.sender_email

  tags = {
    Name = "${local.resource_prefix}-sender-email"
  }
}

# -----------------------------------------------------------------------------
# OPTIONAL: DOMAIN IDENTITY VERIFICATION
# Recommended for production - allows sending from any address @yourdomain.com
# After apply, add the DKIM records to your DNS
# -----------------------------------------------------------------------------

resource "aws_sesv2_email_identity" "domain" {
  count = var.sender_domain != "" ? 1 : 0

  email_identity = var.sender_domain

  dkim_signing_attributes {
    next_signing_key_length = "RSA_2048_BIT"
  }

  tags = {
    Name = "${local.resource_prefix}-sender-domain"
  }
}

# -----------------------------------------------------------------------------
# DATA SOURCES
# -----------------------------------------------------------------------------

data "aws_caller_identity" "current" {}

# -----------------------------------------------------------------------------
# OUTPUTS
# -----------------------------------------------------------------------------

output "configuration_set_name" {
  description = "SES Configuration Set name - use this in sincerely.yml"
  value       = aws_sesv2_configuration_set.sincerely.configuration_set_name
}

output "sns_topic_arn" {
  description = "SNS Topic ARN for SES events"
  value       = aws_sns_topic.ses_events.arn
}

output "iam_user_arn" {
  description = "IAM User ARN for Sincerely"
  value       = aws_iam_user.sincerely.arn
}

output "aws_access_key_id" {
  description = "AWS Access Key ID for Sincerely - add to your environment variables"
  value       = aws_iam_access_key.sincerely.id
}

output "aws_secret_access_key" {
  description = "AWS Secret Access Key for Sincerely - add to your environment variables"
  value       = aws_iam_access_key.sincerely.secret
  sensitive   = true
}

output "sincerely_config" {
  description = "Configuration values for sincerely.yml"
  value = {
    region                 = var.aws_region
    configuration_set_name = aws_sesv2_configuration_set.sincerely.configuration_set_name
    topic_arn              = aws_sns_topic.ses_events.arn
    note                   = "Add AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY to your environment"
  }
}

output "dkim_records" {
  description = "DKIM DNS records to add for domain verification (if using domain identity)"
  value = var.sender_domain != "" ? [
    for token in aws_sesv2_email_identity.domain[0].dkim_signing_attributes[0].tokens :
    {
      name  = "${token}._domainkey.${var.sender_domain}"
      type  = "CNAME"
      value = "${token}.dkim.amazonses.com"
    }
  ] : []
}

output "next_steps" {
  description = "What to do after terraform apply"
  value       = <<-EOT

    Next Steps:

    1. Set environment variables in your Rails app:
       export AWS_REGION="${var.aws_region}"
       export AWS_ACCESS_KEY_ID="<from output above>"
       export AWS_SECRET_ACCESS_KEY="<run: terraform output -raw aws_secret_access_key>"
       export AWS_SES_CONFIGURATION_SET="${aws_sesv2_configuration_set.sincerely.configuration_set_name}"
       export AWS_SNS_TOPIC_ARN="${aws_sns_topic.ses_events.arn}"

    2. Verify your sender identity:
       - Email: Check inbox for verification email from AWS
       - Domain: Add DKIM records to your DNS (see dkim_records output)

    3. Deploy your app with webhook endpoint at: ${var.webhook_url}
       - The SNS subscription will send a confirmation request
       - Sincerely handles this automatically via AwsSesEvents mixin

    4. Request SES production access (if still in sandbox mode):
       - AWS Console > SES > Account dashboard > Request production access

    5. Test by sending an email through Sincerely dashboard!

  EOT
}
