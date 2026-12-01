FactoryBot.define do
  factory :maintenance_request do
    title { 'Broken light' }
    location { '2/F reading room' }
    description { 'The ceiling light keeps flickering.' }
    category { 'electrical' }
    priority { 'medium' }
    facility
    association :reporter, factory: :user
  end
end