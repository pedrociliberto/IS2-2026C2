DEFAULT_NAME_RECOVERY = 'John Doe'.freeze
DEFAULT_EMAIL_RECOVERY = 'user@example.com'.freeze

RECOVERY_SUBMITTED_MESSAGE =
  'We have processed your request. If the email address matches an active ' \
  'account on our platform, we will send you a message with the next steps.'
  .freeze
INVALID_CREDENTIALS_ERROR_MESSAGE = 'Invalid credentials'.freeze

Given('I register with email {string} and password {string}') do |email, password|
  visit '/register'
  fill_in('user_form[name]', with: DEFAULT_NAME_RECOVERY)
  fill_in('user_form[email]', with: email)
  fill_in('user_form[password]', with: password)
  fill_in('user_form[password_confirmation]', with: password)
  click_button('Create')
end

And('I access the recover password page') do
  visit '/recover_password'
end

Given('the generated temporary password will be {string}') do |temporary_password|
  page.driver.post('/temporary_password', temporary_password:)
  @temporary_password = temporary_password
  visit '/recover_password'
end

When('I submit the password recovery form with email {string}') do |email|
  fill_in('password_recover_form[email]', with: email)
  click_button('Recover')
end

When('I log in with the temporary new password') do
  step %(I log in with password "#{@temporary_password}")
end

When('I log in with the old password {string}') do |old_password|
  step %(I log in with password "#{old_password}")
end

When('I log in with password {string}') do |password|
  visit '/login'
  fill_in('user_form[email]', with: DEFAULT_EMAIL_RECOVERY)
  fill_in('user_form[password]', with: password)
  click_button('Login')
end

Then('I should see a message indicating that a recovery email has been sent only if the email address matches an active account') do
  expect(page).to have_content(RECOVERY_SUBMITTED_MESSAGE)
end

Then('I should receive an email containing:') do |table|
  mail_store = "#{Padrino.root}/tmp/emails"
  content = File.read("#{mail_store}/#{DEFAULT_EMAIL_RECOVERY}")
  table.rows_hash.each_value { |value| content.include?(value).should be true }
end

Then('I should see a successful login message') do
  expect(page).to have_content(DEFAULT_EMAIL_RECOVERY)
end

Then('I should see an error message indicating the password is incorrect') do
  expect(page).to have_content(INVALID_CREDENTIALS_ERROR_MESSAGE)
end
