USER_CREATED_MESSAGE = 'User created'.freeze
WEAK_PASSWORD_ERROR_MESSAGE = 'Password must contain at least: 10 characters, ' \
'1 uppercase letter (A-Z), 1 number (0-9).'.freeze
DEFAULT_NAME = 'User1234'.freeze
DEFAULT_EMAIL = 'user1234@test.com'.freeze

When(/^I register with password "(.*?)"$/) do |password|
  visit '/register'
  fill_in('user_form[name]', with: DEFAULT_NAME)
  fill_in('user_form[email]', with: DEFAULT_EMAIL)
  fill_in('user_form[password]', with: password)
  fill_in('user_form[password_confirmation]', with: password)
  click_button('Create')
end

Then(/^I should see a successful registration message$/) do
  page.should have_content(USER_CREATED_MESSAGE)
end

Then(/^I should see an error message indicating the password is not strong enough$/) do
  page.should have_content(WEAK_PASSWORD_ERROR_MESSAGE)
end
