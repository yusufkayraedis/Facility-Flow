class Facility < ApplicationRecord
  has_many :users
  has_many :maintenance_requests, dependent: :destroy

  validates :name, presence: true, uniqueness: true

  def technicians
    users.where(role: "technician").order(:name)
  end
end
