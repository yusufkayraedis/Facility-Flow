FactoryBot.define do
  factory :user do
    sequence(:name) { |n| "User #{n}" }
    sequence(:email) { |n| "user#{n}@example.com" }
    password { 'password' }
    role { 'reporter' }

    factory :dispatcher do
      role { 'dispatcher' }
      facility
    end

    factory :technician do
      role { 'technician' }
      specialty { 'electrical' }
      facility
    end
  end
end