class StatusChange < ApplicationRecord
  belongs_to :maintenance_request
  belongs_to :user

  validates :to_status, presence: true
end