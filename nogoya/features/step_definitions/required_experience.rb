YEAR = ' year'.freeze
YEARS = ' years'.freeze
NO_REQUIRED_EXPERIENCE = 'No experience required'.freeze
REQUIRED_EXPERIENCE_ERROR_MESSAGE = 'Must be a natural number'.freeze
REQUIRED_EXPERIENCE_TOO_HIGH_ERROR_MESSAGE = "Can't be greater than 40 years".freeze

EXPIRATION_DATE_FOR_EXPERIENCE = '2026-01-01'.freeze

When(/^I create a new offer with "(.*?)" years of required experience$/) do |experience|
  visit '/job_offers/new'
  fill_in('job_offer_form[title]', with: 'Ruby Dev')
  fill_in('job_offer_form[experience]', with: experience)
  fill_in('job_offer_form[expiration_date]', with: EXPIRATION_DATE_FOR_EXPERIENCE)
  click_button('Create')
end

When(/^I create a new offer with 1 year of required experience$/) do
  step %(I create a new offer with "1" years of required experience)
end

When(/^I create a new offer without required experience$/) do
  step %(I create a new offer with "Ruby Dev" as the title)
end

Then(/^I should see the offer created with "(.*?)" years of required experience$/) do |experience|
  step %(I should see a offer created confirmation message)
  page.should have_content("#{experience}#{YEARS}")
end

Then(/^I should see the offer created with 1 year of required experience$/) do
  step %(I should see a offer created confirmation message)
  page.should have_content("1#{YEAR}")
end

Then(/^I should see the offer created with no required experience$/) do
  step %(I should see a offer created confirmation message)
  page.should have_content(NO_REQUIRED_EXPERIENCE)
end

Then(/^I should see an error message indicating the required experience is not a natural number$/) do
  page.should have_content(REQUIRED_EXPERIENCE_ERROR_MESSAGE)
end

Then(/^I should see an error message indicating the required experience cannot be greater than 40 years$/) do
  page.should have_content(REQUIRED_EXPERIENCE_TOO_HIGH_ERROR_MESSAGE)
end

Then(/^I should see the offer with "(.*?)" years of required experience$/) do |experience|
  page.should have_content("#{experience}#{YEARS}")
end
