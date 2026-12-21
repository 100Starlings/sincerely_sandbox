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

  # Goes to the Code Snippets card and opens one of its tabs.
  def snippet_link(name)
    link_to SNIPPETS.fetch(name), "#code-snippets", data: { open_tab: name }
  end

  # How much of the daily limit was used, from 0 to 100. A limit of 0 is always full.
  def usage_percentage(count, limit)
    limit.positive? ? (count * 100.0 / limit).clamp(0, 100) : 100
  end

  def time_until_reset
    minutes = ((Time.current.end_of_day - Time.current) / 60).to_i
    hours, minutes = minutes.divmod(60)

    hours.positive? ? "#{hours}h #{minutes}m" : "#{minutes}m"
  end
end
