source "https://rubygems.org"

ruby "3.3.8"

gem "rails", "~> 7.1.5"
gem "sprockets-rails"
gem "puma", ">= 5.0"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "jbuilder"
gem "bcrypt", "~> 3.1.7"
gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "bootsnap", require: false

group :development, :test do
  gem "sqlite3", ">= 1.4"
  gem "debug", platforms: %i[ mri windows ]
  gem "rspec-rails"
  gem "factory_bot_rails"
end

group :development do
  gem "web-console"
end

group :test do
  gem "cucumber-rails", "~> 4.0", require: false
  gem "database_cleaner-active_record"
  gem "capybara"
  gem "simplecov", require: false
end

# Heroku uses PostgreSQL
group :production do
  gem "pg"
end