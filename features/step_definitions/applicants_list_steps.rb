When('I see the applicants list for {string}') do |_offer_title|
  visit '/job_offers/my'
  click_link 'Applicants'
end

Then('There are no applicants listed') do
  expect(page).to have_content('There are no applicants for this offer yet')
end

Then('The applicant with email {string} is listed') do |email|
  expect(page).to have_content(email)
end
