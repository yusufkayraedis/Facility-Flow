FactoryBot.define do
  factory :facility do
    sequence(:name) { |n| "Facility #{n}" }
  end
end