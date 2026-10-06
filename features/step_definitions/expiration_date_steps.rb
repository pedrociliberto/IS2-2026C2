DEFAULT_OFFER_TITLE = 'Ruby Dev'.freeze

OLD_DATE = '2025-07-01'.freeze
CURRENT_DATE = '2026-10-01'.freeze
OFFER_EXPIRED_ERROR_MESSAGE = 'This offer has expired. You can no longer apply to it.'.freeze

When('I create a new offer with expiration date {string}') do |expiration_date|
  visit '/job_offers/new'
  fill_in('job_offer_form[title]', with: DEFAULT_OFFER_TITLE)
  fill_in('job_offer_form[expiration_date]', with: expiration_date)
  click_button('Create')
end

Then('I should see an offer created with expiration date {string}') do |expiration_date|
  step %(I should see a offer created confirmation message)
  page.should have_content(expiration_date)
end

Then('the offer should not be created') do
  visit '/job_offers/my'
  page.should_not have_content(DEFAULT_OFFER_TITLE)
end

Given('I have an offer with expiration date {string}') do |expiration_date|
  step %(I create a new offer with expiration date "#{expiration_date}")
end

Then('I should see the offer with expiration date {string} in my offers list') do |expiration_date|
  visit '/job_offers/my'
  page.should have_content(expiration_date)
end

Given('there is an offer with expiration date {string}') do |expiration_date|
  step %(Today is "#{OLD_DATE}")
  step %(I create a new offer with expiration date "#{expiration_date}")
  step %(I activate the offer)
  step %(Today is "#{CURRENT_DATE}")
end

Then('I should see the offer with expiration date {string}') do |expiration_date|
  visit '/job_offers'
  page.should have_content(expiration_date)
end

When('I apply to the offer') do
  visit '/job_offers'
  step %(I apply as "John" "Doe" with email "applicant@test.com" born on "1970-01-01")
end

Then('I should see an application sent confirmation message') do
  step %(I should see a confirmation message)
end

Then('I should see an error message indicating the offer has expired') do
  page.should have_content(OFFER_EXPIRED_ERROR_MESSAGE)
end
