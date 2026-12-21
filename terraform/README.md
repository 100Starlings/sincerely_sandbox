# Sincerely AWS Infrastructure

Terraform configuration to set up the AWS resources required by Sincerely.

## What Gets Created

| Resource | Purpose |
|----------|---------|
| SES Configuration Set | Enables event tracking for emails |
| SNS Topic | Receives delivery/engagement events from SES |
| SES Event Destinations | Routes send, bounce, delivery, open, click, complaint events to SNS |
| IAM User + Policy | Credentials for sending emails via SES API |
| SNS Subscription | Webhook to your application |
| Email/Domain Identity | (Optional) Sender verification |

## Architecture

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│   Your Rails    │     │   Amazon SES    │     │   Amazon SNS    │
│   Application   │────▶│                 │────▶│                 │
│   (Sincerely)   │     │  Config Set     │     │   Topic         │
└─────────────────┘     └─────────────────┘     └────────┬────────┘
        ▲                                                │
        │                  Webhook (HTTPS)               │
        └────────────────────────────────────────────────┘
                    Events: send, bounce, delivery,
                    open, click, complaint
```

## Prerequisites

1. [Terraform](https://terraform.io) >= 1.0
2. AWS account with appropriate permissions
3. AWS CLI configured with credentials

## Usage

### 1. Configure Variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your values:

```hcl
aws_region   = "us-east-1"
project_name = "sincerely"
environment  = "production"
webhook_url  = "https://your-app.com/ses_webhooks"
sender_domain = "your-domain.com"  # Recommended for production
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review Changes

```bash
terraform plan
```

### 4. Apply

```bash
terraform apply
```

### 5. Get Credentials

```bash
# View all outputs
terraform output

# Get the secret access key
terraform output -raw aws_secret_access_key
```

### 6. Configure Your Rails App

Add to your environment (`.env`, secrets, etc.):

```bash
AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=<from terraform output>
AWS_SECRET_ACCESS_KEY=<from terraform output -raw aws_secret_access_key>

# Both from: terraform output sincerely_config
AWS_SES_CONFIGURATION_SET=<configuration_set_name>
AWS_SNS_TOPIC_ARN=<topic_arn>
```

Your `sincerely.yml` should reference these:

```yaml
defaults: &defaults
  delivery_methods:
    email:
      delivery_system: Sincerely::DeliverySystems::EmailAwsSes
      options:
        region: <%= ENV['AWS_REGION'] %>
        access_key_id: <%= ENV['AWS_ACCESS_KEY_ID'] %>
        secret_access_key: <%= ENV['AWS_SECRET_ACCESS_KEY'] %>
        configuration_set_name: <%= ENV['AWS_SES_CONFIGURATION_SET'] %>
        # Required by the webhook, which answers 403 to any other topic
        topic_arn: <%= ENV['AWS_SNS_TOPIC_ARN'] %>
```

### 7. Verify Sender Identity

**For email verification:**
- Check your inbox for verification email from AWS
- Click the verification link

**For domain verification:**
- Add DKIM records to your DNS
- Run `terraform output dkim_records` to see the records

### 8. Confirm SNS Subscription

When you deploy your app with the webhook endpoint:
1. SNS sends a `SubscriptionConfirmation` request
2. Sincerely's `AwsSesEvents` mixin handles this automatically
3. After confirmation, events start flowing

### 9. Exit SES Sandbox (Production)

New SES accounts are in sandbox mode (can only send to verified emails).

To request production access:
1. AWS Console → SES → Account dashboard
2. Click "Request production access"
3. Fill out the form with your use case

## Security Notes

- **Never commit** `.tfvars` files (they're gitignored)
- **Never commit** `.tfstate` files (contain secrets)
- IAM policy uses minimal permissions (sending emails and verifying addresses in SES)
- Consider using IAM roles instead of access keys in production
- SNS topic policy restricts publishing to your AWS account only

## Customization

### Tighter IAM Permissions

Edit `main.tf` to restrict SES permissions to specific identities:

```hcl
Resource = "arn:aws:ses:${var.aws_region}:${data.aws_caller_identity.current.account_id}:identity/your-domain.com"
```

### Multiple Environments

Create a `.tfvars` file and a workspace per environment, so each one has its own state. With a shared state, applying staging replaces the production resources.

```bash
terraform workspace new production   # later: terraform workspace select production
terraform apply -var-file=production.tfvars

terraform workspace new staging      # later: terraform workspace select staging
terraform apply -var-file=staging.tfvars
```

Resources you already created stay in the `default` workspace. In the same AWS account and region, set each `sender_email` or `sender_domain` in only one environment.

### Remote State

For team usage, configure remote state:

```hcl
terraform {
  backend "s3" {
    bucket = "your-terraform-state"
    key    = "sincerely/terraform.tfstate"
    region = "us-east-1"
  }
}
```

## Troubleshooting

### SNS Subscription Pending Confirmation

- Ensure your webhook endpoint is deployed and accessible
- Check your app logs for the `SubscriptionConfirmation` request
- Verify the endpoint returns 200 OK

### Not Receiving Events

1. Check SES Configuration Set is active
2. Verify Event Destinations are enabled
3. Confirm SNS subscription status (should be "Confirmed")
4. Check that `AWS_SNS_TOPIC_ARN` is set in your app: without it, the webhook answers 403
5. Check CloudWatch logs for errors

### SES Sending Quota

- Default sandbox quota: 200 emails/day
- Request production access for higher limits
- Monitor via AWS Console → SES → Account dashboard

## Destroying Resources

```bash
terraform destroy
```

**Warning:** This will delete all resources including the IAM user and its credentials.

## Resources

- [Sincerely Documentation](https://100starlings.github.io/sincerely/)
- [AWS SES Developer Guide](https://docs.aws.amazon.com/ses/latest/dg/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
