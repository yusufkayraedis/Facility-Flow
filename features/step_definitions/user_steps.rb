Given(/^the following facilities exist:$/) do |facilities_table|
  facilities_table.hashes.each do |facility|
    Facility.create!(name: facility['name'])
  end
end

Given(/^the following users exist:$/) do |users_table|
  users_table.hashes.each do |user|
    User.create!(name: user['name'], email: "#{user['name'].downcase}@example.com",
                 password: 'password', role: user['role'],
                 specialty: user['specialty'].presence,
                 facility: Facility.find_by(name: user['facility']))
  end
end

Given(/^I am logged in as "([^"]*)"$/) do |name|
  log_in_as(name)
end

When(/^I log in as "([^"]*)"$/) do |name|
  log_in_as(name)
end

When(/^I log in as "([^"]*)" with password "([^"]*)"$/) do |name, password|
  log_in_as(name, password)
end

When(/^I log out$/) do
  click_button 'Log out'
end