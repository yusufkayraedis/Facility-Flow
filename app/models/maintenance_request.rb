class MaintenanceRequest < ApplicationRecord
  CATEGORIES = %w[electrical plumbing furniture cleaning security other]
  PRIORITIES = %w[low medium high]
  STATUSES = %w[reported assigned resolved reopened]

  belongs_to :facility
  belongs_to :reporter, class_name: "User"
  belongs_to :assignee, class_name: "User", optional: true

  validates :title, :location, :description, presence: true
  validates :category, inclusion: { in: CATEGORIES }
  validates :priority, inclusion: { in: PRIORITIES }
  validates :status, inclusion: { in: STATUSES }
end