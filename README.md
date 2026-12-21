# Sincerely Sandbox

[![Ruby](https://img.shields.io/badge/Ruby-3.2+-CC342D?logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-8.0+-CC0000?logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Interactive playground and documentation for the [Sincerely](https://github.com/100starlings/sincerely) email notification engine.

## What is this?

The Sincerely Sandbox is a companion application that helps you:

- **Learn** how to integrate Sincerely into your Rails app
- **Explore** the engine's dashboard and features
- **Test** AWS SES integration with Terraform infrastructure

> This is NOT a production application. It's a development tool for understanding and testing Sincerely.

## Quick Start

```bash
# Clone the repository
git clone https://github.com/100starlings/sincerely_sandbox.git
cd sincerely_sandbox

# Install dependencies
bundle install

# Setup database
rails db:create db:migrate

# Configure environment
cp .env.example .env
# Edit .env with your AWS credentials

# Start the server
rails server
```

Visit `http://localhost:3000` to access the sandbox.

## AWS Configuration

To send real emails via Amazon SES:

1. Copy the environment example file:
   ```bash
   cp .env.example .env
   ```

2. Edit `.env` with your AWS credentials

3. Or use our [Terraform module](terraform/) to create all required AWS infrastructure:
   ```bash
   cd terraform
   cp terraform.tfvars.example terraform.tfvars
   terraform init && terraform apply
   ```

4. Set `AWS_SES_CONFIGURATION_SET` and `AWS_SNS_TOPIC_ARN` in `.env`. With Terraform, get both from `terraform output sincerely_config`. Without the topic ARN, the webhook rejects every event and notifications stay in `draft`.

## Features

### Authentication

The sandbox uses Devise with AWS SES email verification:

1. **Register** - Create an account with your email
2. **Verify** - AWS sends a verification email to your address
3. **Login** - Access the dashboard after verification

This flow is required in both local and public modes.

### Developer Hub

The landing page provides:
- Quick start guide with copy-paste code snippets
- AWS setup instructions
- Webhook configuration examples
- Your account info and email usage

### Sincerely Dashboard

Access the full Sincerely engine at `/sincerely`:
- **Dashboard** - Email analytics and metrics
- **Notifications** - View all sent notifications
- **Delivery Events** - Bounces, deliveries, delays
- **Engagement Events** - Opens, clicks, complaints
- **Templates** - Create and manage email templates
- **Send** - Send emails directly from the UI

## Sandbox Modes

The sandbox can run in two modes, controlled by the `SANDBOX_MODE` environment variable.

Authentication is **required in both modes**. The difference is data visibility and extra features.

### Local Mode (`SANDBOX_MODE=local`)

```bash
# .env
SANDBOX_MODE=local
AWS_ACCESS_KEY_ID=your_key
AWS_SECRET_ACCESS_KEY=your_secret
AWS_REGION=us-east-1
```

- See **all** notifications and events (no filtering)
- Verify additional emails for testing (without creating accounts)
- Best for: Local development and testing

### Public Mode (default)

```bash
# .env (SANDBOX_MODE unset or not "local")
AWS_ACCESS_KEY_ID=your_key
AWS_SECRET_ACCESS_KEY=your_secret
AWS_REGION=us-east-1
```

- Users only see **their own** notifications and events
- Privacy protections enabled
- Best for: Shared/public deployments

## Architecture

```
sincerely_sandbox/
├── app/
│   ├── controllers/
│   │   ├── dashboard_controller.rb    # Developer Hub landing page
│   │   └── ses_webhooks_controller.rb # AWS SES webhook handler
│   └── views/
│       └── dashboard/
│           └── index.html.erb         # Developer Hub UI
├── config/
│   ├── initializers/
│   │   ├── sincerely.rb               # Engine configuration
│   │   └── sincerely_events.rb        # Logs failed notifications
│   └── routes.rb                      # Mounts engine at /sincerely
├── lib/
│   └── app_config.rb                  # Centralized app configuration
└── terraform/                         # AWS infrastructure as code
    ├── main.tf
    └── README.md
```

## Upgrading an Existing Checkout

1. Run `bin/rails db:migrate`, which adds the index on `message_id`.
2. Using SES, add `AWS_SES_CONFIGURATION_SET` and `AWS_SNS_TOPIC_ARN` to `.env`. The configuration set used to be fixed as `sincerely-config`.
3. The daily limit per user is now enforced, also in local mode. Raise it with `USER_DAILY_EMAIL_LIMIT`.

## Troubleshooting

| Problem | Cause |
|---|---|
| The SES webhook answers 403 | `AWS_SNS_TOPIC_ARN` is missing or is not the topic that sent the event |
| A send fails with "daily limit reached" | `USER_DAILY_EMAIL_LIMIT` (10 by default) or `APP_DAILY_EMAIL_LIMIT` (200) |
| "Error sending verification email" when registering | The AWS credentials or region are missing or wrong. The account is not created; fix `.env` and register again |

## Links

| Resource | URL |
|----------|-----|
| Sincerely Engine | [GitHub](https://github.com/100starlings/sincerely) |
| RubyGems | [sincerely](https://rubygems.org/gems/sincerely) |
| Landing Page | [100starlings.github.io/sincerely](https://100starlings.github.io/sincerely/) |
| Terraform Module | [terraform/](terraform/) |

## Development

### Requirements

- Ruby 3.2+
- Rails 8.0+
- SQLite3

## License

MIT License - See [LICENSE](LICENSE) for details.
