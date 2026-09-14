Given(/^only a "(.*?)" offer exists in the offers list$/) do |job_title|
  @job_offer = JobOffer.new(title: job_title, location: 'a nice job', description: 'a nice job')
  @job_offer.owner = UserRepository.new.first
  @job_offer.is_active = true

  JobOfferRepository.new.save @job_offer
end

Given(/^I access the offers list page$/) do
  visit '/job_offers'
end

Given('Today is {string}') do |date|
  page.driver.post('/date', date:)
end

When('I apply as {string} {string} with email {string} born on {string}') do |first_name, last_name, email, birthdate|
  click_link 'Apply'
  fill_in('job_application_form[applicant_first_name]', with: first_name)
  fill_in('job_application_form[applicant_last_name]', with: last_name)
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[applicant_birthdate]', with: birthdate)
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

Then('I receive an error message {string}') do |error_message|
  page.should have_content(error_message)
end
