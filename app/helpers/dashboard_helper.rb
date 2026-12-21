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
end
