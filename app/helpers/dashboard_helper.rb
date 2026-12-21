module DashboardHelper
  # Tabs of the Code Snippets card, in order. Each one renders dashboard/snippets/_<name>.
  SNIPPETS = {
    send: "Send Email",
    ses: "SES Config",
    aws: "AWS Setup",
    mailjet: "Mailjet",
    sms: "SMS",
    webhook: "Webhooks",
    errors: "Errors",
    events: "Failure Events",
    status: "Check Status",
    auth: "Authentication"
  }.freeze

  # Opens a tab of the Code Snippets card.
  def snippet_link(name)
    link_to SNIPPETS.fetch(name), "#", onclick: "document.querySelector('[data-tab=#{name}]').click(); return false;"
  end

  # How much of the daily limit was used, from 0 to 100. A limit of 0 is always full.
  def usage_percentage(count, limit)
    limit.positive? ? (count * 100.0 / limit).clamp(0, 100) : 100
  end
end
