INQUIRY_SENT_MESSAGE = 'Inquiry sent'.freeze
EMPTY_FIELDS_ERROR_MESSAGE = 'Fields cannot be left empty'.freeze
DESCRIPTION_TOO_LONG_ERROR_MESSAGE = 'Description cannot be longer than 500 characters'.freeze

Given('there is an offer {string} created by a job offerer') do |title|
  step %(A "#{title}" offer exists in the offers list)
end

Given('I am on the inquiry page of the offer {string}') do |title|
  visit '/job_offers'
  find("[data-title='#{title}']").click_link('Inquire')
end

When('I inquire with name {string}, last name {string}, email {string} and description {string}') do |name, last_name, email, description|
  fill_in('job_offer_inquiry_form[name]', with: name)
  fill_in('job_offer_inquiry_form[last_name]', with: last_name)
  fill_in('job_offer_inquiry_form[email]', with: email)
  fill_in('job_offer_inquiry_form[description]', with: description)
  click_button('Send')
end

When('I inquire with a description of {int} characters') do |length|
  description = 'a' * length
  step %(I inquire with name "Juan", last name "Allegri", email "j@a.com" and description "#{description}")
end

Then('I should see an inquiry sent confirmation message') do
  page.should have_content(INQUIRY_SENT_MESSAGE)
end

Then('I should see an error message indicating that fields cannot be left empty') do
  page.should have_content(EMPTY_FIELDS_ERROR_MESSAGE)
end

Then('I should see an error message indicating the description cannot be longer than 500 characters') do
  page.should have_content(DESCRIPTION_TOO_LONG_ERROR_MESSAGE)
end

Then('the job offerer should receive an email about the offer {string} containing:') do |title, table|
  mail_store = "#{Padrino.root}/tmp/emails"
  content = File.read("#{mail_store}/#{@job_offer.owner.email}")
  content.include?(title).should be true
  table.rows_hash.each_value { |value| content.include?(value).should be true }
end

Then('the job offerer should receive an email') do
  mail_store = "#{Padrino.root}/tmp/emails"
  File.exist?("#{mail_store}/#{@job_offer.owner.email}").should be true
end

Then('the job offerer should not receive an email') do
  mail_store = "#{Padrino.root}/tmp/emails"
  File.exist?("#{mail_store}/#{@job_offer.owner.email}").should be false
end
