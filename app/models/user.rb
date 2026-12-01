class User < ApplicationRecord
  ROLES = %w[reporter dispatcher technician]
  SPECIALTIES = %w[electrical plumbing furniture cleaning security]

  has_secure_password

  belongs_to :facility, optional: true
  has_many :reported_requests, class_name: "MaintenanceRequest", foreign_key: :reporter_id

  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :role, inclusion: { in: ROLES }
  validates :facility, presence: true, if: :staff?
  validates :specialty, inclusion: { in: SPECIALTIES }, if: :technician?

  before_save { self.email = email.downcase }

  def reporter?
    role == "reporter"
  end

  def dispatcher?
    role == "dispatcher"
  end

  def technician?
    role == "technician"
  end

  def staff?
    dispatcher? || technician?
  end

  def staff_of?(other_facility)
    staff? && other_facility.present? && facility_id == other_facility.id
  end

  def dispatcher_of?(other_facility)
    dispatcher? && staff_of?(other_facility)
  end

  def role_label
    technician? ? "#{specialty} technician" : role
  end
end
