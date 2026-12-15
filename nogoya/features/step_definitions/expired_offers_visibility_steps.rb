MY_OFFERS_PATH = '/job_offers/my'.freeze

When('I search for the offer') do
  visit '/job_offers'
  fill_in('q', with: DEFAULT_OFFER_TITLE)
  click_button('search')
end

Then('I should see the offer in the offers list') do
  expect(page.status_code).to eq(200)
  page.should have_content(DEFAULT_OFFER_TITLE)
end

Then('I should not see the offer in the offers list') do
  expect(page.status_code).to eq(200)
  page.should_not have_content(DEFAULT_OFFER_TITLE)
end

Then('the offer should be deactivated') do
  visit MY_OFFERS_PATH
  page.should have_content(DEFAULT_OFFER_TITLE)
  page.should have_content('false')
  page.should_not have_button('Activate')
end
