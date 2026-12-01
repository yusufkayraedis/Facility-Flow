class Facility < ApplicationRecord
  has_many :users

  validates :name, presence: true, uniqueness: true

  def technicians
    users.where(role: "technician").order(:name)
  end
end
