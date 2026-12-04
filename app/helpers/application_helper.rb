module ApplicationHelper
  STATUS_COLORS = {
    "reported" => "secondary",
    "assigned" => "primary",
    "resolved" => "success",
    "reopened" => "warning text-dark"
  }

  PRIORITY_COLORS = {
    "low" => "light text-dark",
    "medium" => "info text-dark",
    "high" => "danger"
  }

  def status_badge(status)
    tag.span(status, class: "badge bg-#{STATUS_COLORS.fetch(status, 'secondary')}")
  end

  def priority_badge(priority)
    tag.span(priority.capitalize, class: "badge bg-#{PRIORITY_COLORS.fetch(priority, 'secondary')}")
  end
end