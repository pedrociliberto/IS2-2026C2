require 'integration_spec_helper'

describe JobOfferRepository, :integration do
  let(:repository) { described_class.new }

  let(:owner) do
    user = User.register_with_strong_password('Joe', 'joe@doe.com', 'Large_secure_pwd1')
    UserRepository.new.save(user)
    user
  end

  describe 'find' do
    it 'finds a job offer by id' do
      job_offer = JobOffer.new(JobOfferDetails.new(owner, 'a title'), Date.new(2026, 1, 10), Date.new(2026, 1, 1))
      repository.save(job_offer)
      expect(repository.find(job_offer.id).id).to eq(job_offer.id)
    end

    it 'rescues required experience correctly' do
      job_offer = JobOffer.new(JobOfferDetails.new(owner, 'a title', nil, nil, 5), Date.new(2026, 1, 10),
                               Date.new(2026, 1, 1))
      repository.save(job_offer)
      expect(repository.find(job_offer.id).experience).to eq(JobOfferExperience.new(5))
    end
  end

  describe 'deactive_old_offers' do
    let!(:today_offer) do
      today_offer = JobOffer.new(JobOfferDetails.new(owner, 'a title'), Date.new(2026, 1, 10), Date.new(2026, 1, 1),
                                 true)
      today_offer.updated_on = Date.today
      repository.save(today_offer)
      today_offer
    end

    let!(:thirty_day_offer) do
      thirty_day_offer = JobOffer.new(JobOfferDetails.new(owner, 'a title'), Date.new(2026, 1, 10),
                                      Date.new(2026, 1, 1), true)
      thirty_day_offer.updated_on = Date.today - 45
      repository.save(thirty_day_offer)
      thirty_day_offer
    end

    it 'should deactivate offers updated 45 days ago' do
      repository.deactivate_old_offers

      updated_offer = repository.find(thirty_day_offer.id)
      expect(updated_offer.is_active).to eq false
    end

    it 'should not deactivate offers created today' do
      repository.deactivate_old_offers

      not_updated_offer = repository.find(today_offer.id)
      expect(not_updated_offer.is_active).to eq true
    end
  end

  describe 'all_active_not_expired' do
    def save_offer(expiration_date, is_active)
      job_offer = JobOffer.new(JobOfferDetails.new(owner, 'a title'), expiration_date, Date.new(2026, 1, 1), is_active)
      repository.save(job_offer)
      job_offer
    end

    def active_not_expired_offer_ids
      repository.all_active_not_expired(Date.new(2026, 3, 1)).map(&:id)
    end

    it 'returns active offers that are not expired' do
      offer = save_offer(Date.new(2026, 3, 10), true)
      expect(active_not_expired_offer_ids).to include(offer.id)
    end

    it 'returns active offers that expire on the current date' do
      offer = save_offer(Date.new(2026, 3, 1), true)
      expect(active_not_expired_offer_ids).to include(offer.id)
    end

    it 'does not return expired offers' do
      offer = save_offer(Date.new(2026, 2, 20), true)
      expect(active_not_expired_offer_ids).not_to include(offer.id)
    end

    it 'does not return inactive offers' do
      offer = save_offer(Date.new(2026, 3, 10), false)
      expect(active_not_expired_offer_ids).not_to include(offer.id)
    end
  end

  describe 'search_active_not_expired_by_title' do
    def save_offer(title, expiration_date)
      job_offer = JobOffer.new(JobOfferDetails.new(owner, title), expiration_date, Date.new(2026, 1, 1), true)
      repository.save(job_offer)
      job_offer
    end

    def found_offer_ids(title)
      repository.search_active_not_expired_by_title(title, Date.new(2026, 3, 1)).map(&:id)
    end

    it 'returns active offers that are not expired and match the title' do
      offer = save_offer('Ruby Dev', Date.new(2026, 3, 10))
      expect(found_offer_ids('Ruby')).to include(offer.id)
    end

    it 'does not return expired offers that match the title' do
      offer = save_offer('Ruby Dev', Date.new(2026, 2, 20))
      expect(found_offer_ids('Ruby')).not_to include(offer.id)
    end
  end
end
