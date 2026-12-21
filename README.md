# Sincerely Sandbox

[![Ruby](https://img.shields.io/badge/Ruby-3.2+-CC342D?logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-8.0+-CC0000?logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Interactive playground and documentation for the [Sincerely](https://github.com/100starlings/sincerely) email notification engine.

## What is this?

The Sincerely Sandbox is a companion application that helps you:

- **Learn** how to integrate Sincerely into your Rails app
- **Explore** the engine's dashboard and features
- **Test** Amazon SES, with Terraform infrastructure, or Mailjet, without an AWS account
- **Try** SMS through the Webex Connect sandbox (optional)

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
# Edit .env: choose the email provider and set its credentials

# Start the server
rails server
```

Visit `http://localhost:3000` to access the sandbox.

## Sincerely Version

| Sandbox | Works with Sincerely |
|---|---|
| `main` | 2.1.0, from the gem's `mailjet-release` branch until it is released |
| Up to commit `5bde485` | 1.0.0 |

Update this table when the gem version changes in the `Gemfile`. The developer hub footer shows the version in use.

To run the sandbox with your own checkout of the gem, on the same branch as in the `Gemfile`:

```bash
bundle config set --local local.sincerely ../sincerely
```

Undo it with `bundle config unset --local local.sincerely`.

## Email Provider

`EMAIL_PROVIDER` chooses the provider when the app boots. Restart the server after changing it.

| | `ses` (default) | `mailjet` |
|---|---|---|
| Modes | Local and public | Local only: requires `SANDBOX_MODE=local` |
| AWS account | Required | Not needed |
| New accounts | Verified by email through AWS | Can sign in right away |

The app does not start with an unknown provider, or with Mailjet outside local mode.

Accounts created with Mailjet stay unverified. After switching back to SES, sign in and click **Check Status** to have AWS verify the address.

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

## Mailjet Configuration

1. Set in `.env`:
   ```bash
   SANDBOX_MODE=local
   EMAIL_PROVIDER=mailjet
   MAILJET_API_KEY=your_api_key
   MAILJET_SECRET_KEY=your_secret_key
   MAILJET_WEBHOOK_USERNAME=choose_a_username
   MAILJET_WEBHOOK_PASSWORD=choose_a_password
   ```
   Accounts in the US region also need `MAILJET_API_URL=https://api.us.mailjet.com`.

2. In Mailjet, validate the sender address or domain, and use it as the sender of your templates.

3. To receive events, expose the app with a tunnel. ngrok (`ngrok-free.dev`, `ngrok.io`) and Cloudflare (`trycloudflare.com`) hosts are allowed in development:
   ```bash
   cloudflared tunnel --url http://localhost:3000
   ```

4. In Mailjet's event notification settings (Event API), set this URL for the sent, open, click, bounce, blocked and spam events, with **Group Events** on:
   ```
   https://USERNAME:PASSWORD@your-tunnel.trycloudflare.com/mailjet_webhooks
   ```
   URL-encode the password if it has special characters. Open and click events also need tracking turned on in Mailjet.

## SMS (optional)

SMS goes through the Webex Connect sandbox, which **sends real messages**, only to numbers verified in Webex. Set in `.env` or `.env.local`:

```bash
SANDBOX_MODE=local
SMS_SANDBOX_API_KEY=your_service_key
SMS_SANDBOX_SENDER=your_from_number
```

Restart the server. **Send** then shows the **SMS sandbox** notice, and **Templates** has a **New SMS Template** button. Without both variables, or outside local mode, SMS stays hidden. See the [SMS guide](https://github.com/100starlings/sincerely/blob/main/docs/sms.md) for details.

## Features

### Authentication

The sandbox uses Devise. With Amazon SES, new accounts are verified by email through AWS:

1. **Register** - Create an account with your email
2. **Verify** - AWS sends a verification email to your address
3. **Login** - Access the dashboard after verification

With Mailjet, there is no verification: register and log in. Authentication is required in both local and public modes.

### Developer Hub

The landing page provides:
- Quick start guide with copy-paste code snippets
- AWS setup instructions
- Webhook configuration examples
- Your account info, email provider and daily usage

### Sincerely Dashboard

Access the full Sincerely engine at `/sincerely`:
- **Dashboard** - Email analytics and metrics
- **Notifications** - View all sent notifications
- **Delivery Events** - Bounces, deliveries, delays
- **Engagement Events** - Opens, clicks, complaints
- **Templates** - Create and manage email templates
- **Send** - Send emails, and SMS when configured, directly from the UI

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
- Verify additional emails for testing, without creating accounts (Amazon SES)
- Can use Mailjet and SMS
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
│   │   ├── mailjet_webhooks_controller.rb # Mailjet webhook handler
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

1. Install the Ruby version in `.ruby-version` and run `bundle install`. The gem now comes from GitHub, not from `../sincerely`.
2. Run `bin/rails db:migrate`, which adds the index on `message_id`.
3. Using SES, add `AWS_SES_CONFIGURATION_SET` and `AWS_SNS_TOPIC_ARN` to `.env`. The configuration set used to be fixed as `sincerely-config`.
4. The daily limit per user is now enforced, also in local mode. It counts the messages the provider took, emails and SMS. Raise it with `USER_DAILY_EMAIL_LIMIT`.

## Troubleshooting

| Problem | Cause |
|---|---|
| The SES webhook answers 403 | `AWS_SNS_TOPIC_ARN` is missing or is not the topic that sent the event |
| The Mailjet webhook answers 401 | The URL has no credentials, they don't match `MAILJET_WEBHOOK_USERNAME` and `MAILJET_WEBHOOK_PASSWORD`, or these are not set |
| A send fails with "daily limit reached" | `USER_DAILY_EMAIL_LIMIT` (10 by default) or `APP_DAILY_EMAIL_LIMIT` (200) |
| "Error sending verification email" when registering | The AWS credentials or region are missing or wrong. The account is not created; fix `.env` and register again |
| SMS does not show | Set both SMS variables and `SANDBOX_MODE=local`, then restart |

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
