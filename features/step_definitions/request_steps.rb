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