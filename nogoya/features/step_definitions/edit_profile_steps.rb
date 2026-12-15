EDIT_PROFILE_PATH = '/edit_profile'.freeze
LOGIN_PATH = '/login'.freeze
EDIT_PROFILE_EMAIL = 'johndoe@example.com'.freeze

PROFILE_UPDATED_MESSAGE = 'Profile updated'.freeze
EMPTY_NAME_ERROR_MESSAGE = "Name can't be blank".freeze
PASSWORDS_DO_NOT_MATCH_ERROR_MESSAGE = 'Passwords do not match'.freeze

Given('I am logged in as {string} with password {string}') do |name, password|
  @profile_name = name
  @profile_password = password

  visit '/register'
  fill_in('user_form[name]', with: name)
  fill_in('user_form[email]', with: EDIT_PROFILE_EMAIL)
  fill_in('user_form[password]', with: password)
  fill_in('user_form[password_confirmation]', with: password)
  click_button('Create')

  step %(I log in with email "#{EDIT_PROFILE_EMAIL}" and password "#{password}")
  page.should have_content(EDIT_PROFILE_EMAIL)
end

When('I log in with email {string} and password {string}') do |email, password|
  visit LOGIN_PATH
  fill_in('user_form[email]', with: email)
  fill_in('user_form[password]', with: password)
  click_button('Login')
end

Given('I am on the edit profile page') do
  visit EDIT_PROFILE_PATH
  expect(page.status_code).to eq(200)
end

When('I update my profile with name {string}, password {string} and confirmation {string}') do |name, password, confirmation|
  fill_in('edit_form[name]', with: name)
  fill_in('edit_form[new_password]', with: password)
  fill_in('edit_form[password_confirmation]', with: confirmation)
  click_button('Save')
end

Then('I should see a profile updated confirmation message') do
  page.should have_content(PROFILE_UPDATED_MESSAGE)
end

Then('I should be on the edit profile page') do
  page.should have_current_path(EDIT_PROFILE_PATH)
end

Then('I should be on the login page') do
  page.should have_current_path(LOGIN_PATH)
end

Then('my name should be {string}') do |name|
  UserRepository.new.find_by_email(EDIT_PROFILE_EMAIL).name.should eq name
end

Then('I am able to log in with password {string}') do |password|
  visit '/logout'
  step %(I log in with email "#{EDIT_PROFILE_EMAIL}" and password "#{password}")
  page.should have_content(EDIT_PROFILE_EMAIL)
end

Then('I should see an error message indicating the name cannot be empty') do
  page.should have_content(EMPTY_NAME_ERROR_MESSAGE)
end

Then('I should see an error message indicating the passwords do not match') do
  page.should have_content(PASSWORDS_DO_NOT_MATCH_ERROR_MESSAGE)
end

Then('my profile should remain unchanged') do
  step %(my name should be "#{@profile_name}")
  step %(I am able to log in with password "#{@profile_password}")
end

Then('I should see the name field with {string}') do |name|
  page.should have_field('edit_form[name]', with: name)
end

Then('I should see the email field with {string}') do |email|
  page.should have_field('edit_form[email]', with: email)
end

Then('the password fields should be empty') do
  find_field('edit_form[new_password]').value.to_s.should be_empty
  find_field('edit_form[password_confirmation]').value.to_s.should be_empty
end
