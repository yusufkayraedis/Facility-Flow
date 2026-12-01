module LoginHelper
  def log_in_as(name, password = 'password')
    user = User.find_by!(name: name)
    visit login_path
    fill_in 'Email', with: user.email
    fill_in 'Password', with: password
    click_button 'Log in'
  end
end

World(LoginHelper)