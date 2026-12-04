class Message < ApplicationRecord
  belongs_to :maintenance_request
  belongs_to :user

  validates :body, presence: true, length: { maximum: 1000 }
  validate :user_takes_part_in_request

  private

  def user_takes_part_in_request
    return if maintenance_request.nil? || user.nil?

    errors.add(:base, "You cannot write messages on this request") unless maintenance_request.participant?(user)
  end
end