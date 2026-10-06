CONTACT_INFORMATION_SENT_MESSAGE = 'Contact information sent'.freeze
REVIEW_ERRORS_MESSAGE = 'Please review the errors'.freeze
ALREADY_APPLIED_MESSAGE = 'Already applied with this email'.freeze
UNDERAGE_MESSAGE = 'Must be at least 18 years old to apply'.freeze

Given('(A)(only a) {string} offer exists in the offers list') do |job_title|
  user = UserRepository.new.first
  details = JobOfferDetails.new(user, job_title, 'a nice job', 'a nice job')
  @job_offer = JobOffer.new(details, Date.new(2026, 10, 1), Date.new(2026, 1, 1), true, 1)

  JobOfferRepository.new.save @job_offer
end

Given(/^I access the offers list page$/) do
  visit '/job_offers'
end

Given('Today is {string}') do |date|
  JobVacancy::App.settings.date_provider.fix_current_date(Date.parse(date))
end

When('I apply as {string} {string} with email {string} born on {string}') do |first_name, last_name, email, birthdate|
  click_link 'Apply'
  fill_in('job_application_form[applicant_first_name]', with: first_name)
  fill_in('job_application_form[applicant_last_name]', with: last_name)
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[applicant_birthdate]', with: birthdate)
  click_button('Apply')
end

When('I apply with name {string}') do |name|
  step %(I apply as "#{name}" "Doe" with email "applicant@test.com" born on "1970-01-01")
end

When('I apply with email {string}') do |email|
  step %(I apply as "John" "Doe" with email "#{email}" born on "1970-01-01")
end

When('I apply with birthdate {string}') do |birthdate|
  step %(I apply as "John" "Doe" with email "applicant@test.com" born on "#{birthdate}")
end

When('I apply to {string} offer with email {string}') do |job_title, email|
  visit '/job_offers'
  find("[data-title='#{job_title}']").click_link('Apply')
  fill_in('job_application_form[applicant_first_name]', with: 'John')
  fill_in('job_application_form[applicant_last_name]', with: 'Doe')
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[applicant_birthdate]', with: '1970-01-01')
  click_button('Apply')
end

When('Someone applied with email {string}') do |email|
  visit '/job_offers'
  step %(I apply as "John" "Doe" with email "#{email}" born on "1970-01-01")
end

Then(/^I should receive a mail with offerer info$/) do
  mail_store = "#{Padrino.root}/tmp/emails"
  file = File.open("#{mail_store}/applicant@test.com", 'r')
  content = file.read
  content.include?(@job_offer.title).should be true
  content.include?(@job_offer.location).should be true
  content.include?(@job_offer.description).should be true
  content.include?(@job_offer.owner.email).should be true
  content.include?(@job_offer.owner.name).should be true
end

Then('I should receive two emails with offerer info') do
  mail_store = "#{Padrino.root}/tmp/emails"
  file1 = File.open("#{mail_store}/applicant@test.com", 'r')
  content1 = file1.read
  content1.include?('Web Programmer').should be true
  content1.include?('Software Engineer').should be true
end

Then('I should see a confirmation message') do
  page.should have_content(CONTACT_INFORMATION_SENT_MESSAGE)
end

Then('I should see an error message') do
  page.should have_content(REVIEW_ERRORS_MESSAGE)
end

Then('I should see an error message for repeated email') do
  page.should have_content(ALREADY_APPLIED_MESSAGE)
end

Then('I should see an error message for underage applicant') do
  page.should have_content(UNDERAGE_MESSAGE)
end
