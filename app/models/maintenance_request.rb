class MaintenanceRequest < ApplicationRecord
  CATEGORIES = %w[electrical plumbing furniture cleaning security other]
  PRIORITIES = %w[low medium high]
  STATUSES = %w[reported assigned resolved reopened]

  belongs_to :facility
  belongs_to :reporter, class_name: "User"
  belongs_to :assignee, class_name: "User", optional: true
  has_many :status_changes, -> { order(:id) }, dependent: :destroy
  has_many :messages, -> { order(:id) }, dependent: :destroy

  validates :title, :location, :description, presence: true
  validates :category, inclusion: { in: CATEGORIES }
  validates :priority, inclusion: { in: PRIORITIES }
  validates :status, inclusion: { in: STATUSES }
  validates :resolution_note, presence: true, if: :resolved?

  after_create :record_initial_status

  def self.with_facility(facility_id)
    if facility_id.blank?
      all
    else
      where(facility_id: facility_id)
    end
  end

  def self.with_category(category)
    if category.blank?
      all
    else
      where(category: category)
    end
  end

  def self.with_priority(priority)
    if priority.blank?
      all
    else
      where(priority: priority)
    end
  end

  def self.with_status(status)
    if status.blank?
      all
    else
      where(status: status)
    end
  end

  def self.waiting_for_assignment
    where(status: %w[reported reopened])
  end

  # Who can see which requests
  def self.visible_to(user)
    if user.dispatcher?
      where(facility_id: user.facility_id)
    elsif user.technician?
      where(facility_id: user.facility_id, assignee_id: user.id)
    else
      where(reporter_id: user.id)
    end
  end

  def assignable?
    %w[reported reopened].include?(status)
  end

  def resolvable?
    status == "assigned"
  end

  def resolved?
    status == "resolved"
  end

  def reopenable_by?(user)
    resolved? && user == reporter
  end

  # Matching technicians come first
  def technician_options
    facility.technicians.sort_by { |technician| [technician.specialty == category ? 0 : 1, technician.name] }
  end


  # People who can write messages on this request
  def participant?(user)
    user == reporter || user == assignee || user.dispatcher_of?(facility)
  end

  # Status changes and messages, oldest first
  def timeline
    (status_changes.includes(:user) + messages.includes(:user)).sort_by(&:created_at)
  end

  def assign(technician, by:)
    errors.clear
    if !by.dispatcher_of?(facility)
      errors.add(:base, "Only the dispatcher of this facility can assign requests")
    elsif !assignable?
      errors.add(:base, "Only reported or reopened requests can be assigned")
    elsif technician.nil? || !technician.technician? || !technician.staff_of?(facility)
      errors.add(:assignee, "must be a technician of this facility")
    end
    return false if errors.any?

    change_status("assigned", by, note: "Assigned to #{technician.name}", assignee: technician)
  end

  def resolve(note, by:)
    errors.clear
    if assignee.nil? || by != assignee
      errors.add(:base, "Only the assigned technician can resolve this request")
    elsif !resolvable?
      errors.add(:base, "Only assigned requests can be resolved")
    end
    return false if errors.any?

    change_status("resolved", by, note: note, resolution_note: note)
  end

  def reopen(by:)
    errors.clear
    if by != reporter
      errors.add(:base, "Only the student who reported it can reopen this request")
    elsif !resolved?
      errors.add(:base, "Only resolved requests can be reopened")
    end
    return false if errors.any?

    change_status("reopened", by)
  end

  private

  def change_status(new_status, user, note: nil, **changes)
    old_status = status
    assign_attributes(changes.merge(status: new_status))
    return false unless save

    status_changes.create!(user: user, from_status: old_status, to_status: new_status, note: note)
    true
  end

  def record_initial_status
    status_changes.create!(user: reporter, to_status: status)
  end
end