require_relative '../models/user'
require_relative '../models/job_offer'

user_repository = UserRepository.new
unless user_repository.all.count.positive?
  test_user = User.register_with_strong_password('Offerer', 'offerer@test.com', 'Large_Passw0rd!1')

  user_repository.save test_user
end

test_user = user_repository.find_by_email 'offerer@test.com'

offer_repository = JobOfferRepository.new

return unless offer_repository.all.count.zero?

ruby_details = JobOfferDetails.new(test_user, 'Ruby Dev', 'Baires, Argentina', 'Remote')
ruby_offer = JobOffer.new(ruby_details, Date.new(2026, 1, 10), Date.new(2026, 1, 10), true)
offer_repository.save ruby_offer

node_details = JobOfferDetails.new(test_user, 'Node Dev', 'Rio, Brazil', 'Remote')
node_offer = JobOffer.new(node_details, Date.new(2026, 1, 10), Date.new(2026, 1, 10), true)
offer_repository.save node_offer
