When(/^I report "([^"]*)" at "([^"]*)" in the "([^"]*)" category$/) do |title, facility, category|
  visit new_maintenance_request_path
  select facility, from: 'Building'
  select category.capitalize, from: 'Category'
  fill_in 'Title', with: title
  fill_in 'Location', with: '3/F quiet zone'
  fill_in 'Description', with: 'One leg of the desk is loose.'
  select 'High', from: 'Priority'
  click_button 'Submit request'
end

When(/^I report an issue without a title$/) do
  visit new_maintenance_request_path
  select 'University Library', from: 'Building'
  fill_in 'Location', with: '3/F quiet zone'
  fill_in 'Description', with: 'Something is broken.'
  click_button 'Submit request'
end

Then(/^the request status should be "([^"]*)"$/) do |status|
  expect(find('#status')).to have_content(status)
end


Given(/^the following requests exist:$/) do |requests_table|
  requests_table.hashes.each do |row|
    MaintenanceRequest.create!(title: row['title'],
                               reporter: User.find_by!(name: row['reporter']),
                               facility: Facility.find_by!(name: row['facility']),
                               category: row['category'] || 'electrical',
                               priority: row['priority'] || 'medium',
                               location: '2/F reading room',
                               description: 'Please have a look.')
  end
end

Given(/^"([^"]*)" is assigned to "([^"]*)"$/) do |title, name|
  ticket = MaintenanceRequest.find_by!(title: title)
  dispatcher = User.find_by!(role: 'dispatcher', facility: ticket.facility)
  ticket.assign(User.find_by!(name: name), by: dispatcher)
end

When(/^I assign "([^"]*)" to "([^"]*)"$/) do |title, name|
  visit maintenance_request_path(MaintenanceRequest.find_by!(title: title))
  select name, from: 'Assign to'
  click_button 'Assign'
end

When(/^I resolve "([^"]*)" with the note "([^"]*)"$/) do |title, note|
  visit maintenance_request_path(MaintenanceRequest.find_by!(title: title))
  fill_in 'Resolution note', with: note
  click_button 'Mark as resolved'
end


Given(/^"([^"]*)" was resolved by "([^"]*)"$/) do |title, name|
  ticket = MaintenanceRequest.find_by!(title: title)
  technician = User.find_by!(name: name)
  ticket.assign(technician, by: User.find_by!(role: 'dispatcher', facility: ticket.facility))
  ticket.resolve('Replaced the bulb', by: technician)
end

When(/^I reopen "([^"]*)"$/) do |title|
  visit maintenance_request_path(MaintenanceRequest.find_by!(title: title))
  click_button 'Reopen request'
end

Then(/^I should not see a "([^"]*)" button$/) do |label|
  expect(page).not_to have_button(label)
end


When(/^I filter requests by (priority|status) "([^"]*)"$/) do |field, value|
  visit maintenance_requests_path
  select value, from: field.capitalize
  click_button 'Filter'
end

Then(/^I should (not )?see "([^"]*)" in the request list$/) do |no, text|
  within('#all-requests') do
    if no
      expect(page).not_to have_content(text)
    else
      expect(page).to have_content(text)
    end
  end
end


When(/^I send the message "([^"]*)" on "([^"]*)"$/) do |body, title|
  visit maintenance_request_path(MaintenanceRequest.find_by!(title: title))
  fill_in 'Write a message', with: body
  click_button 'Send message'
end

Then(/^I should see "([^"]*)" before "([^"]*)" in the history$/) do |e1, e2|
  expect(find('#timeline').text).to match(/#{Regexp.escape(e1)}.*#{Regexp.escape(e2)}/m)
end