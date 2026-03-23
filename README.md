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

## Features

### Authentication

The sandbox uses Devise with AWS SES email verification:

1. **Register** - Create an account with your email
2. **Verify** - AWS sends a verification email to your address
3. **Login** - Access the dashboard after verification

This ensures users can only send test emails to their own verified addresses.

### Developer Hub

The landing page provides:
- Quick start guide with copy-paste code snippets
- AWS setup instructions
- Webhook configuration examples

### Sincerely Dashboard

Access the full Sincerely engine at `/sincerely`:
- **Dashboard** - Email analytics and metrics
- **Notifications** - View all sent notifications
- **Delivery Events** - Bounces, deliveries, delays
- **Engagement Events** - Opens, clicks, complaints
- **Templates** - Create and manage email templates
- **Send** - Send emails directly from the UI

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
│   │   └── sincerely.rb               # Engine configuration
│   └── routes.rb                      # Mounts engine at /sincerely
├── lib/
│   └── app_config.rb                  # Centralized app configuration
└── terraform/                         # AWS infrastructure as code
    ├── main.tf
    └── README.md
```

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
