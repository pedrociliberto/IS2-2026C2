require 'integration_spec_helper'

describe JobOfferRepository, :integration do
  let(:repository) { described_class.new }

  let(:owner) do
    user = User.new(name: 'Joe', email: 'joe@doe.com', crypted_password: 'secure_pwd')
    UserRepository.new.save(user)
    user
  end

  describe 'find' do
    it 'finds a job offer by id' do
      job_offer = JobOffer.new(title: 'a title', is_active: true, user_id: owner.id)
      repository.save(job_offer)
      found_job_offer = repository.find(job_offer.id)
      expect(found_job_offer.id).to eq(job_offer.id)
    end

    it 'rescues required experience correctly' do
      job_offer = JobOffer.new(title: 'a title', experience: 5, is_active: true, user_id: owner.id)
      repository.save(job_offer)
      found_job_offer = repository.find(job_offer.id)
      expect(found_job_offer.experience).to eq(JobOfferExperience.new(5))
    end
  end

  describe 'deactive_old_offers' do
    let!(:today_offer) do
      today_offer = JobOffer.new(title: 'a title',
                                 updated_on: Date.today,
                                 is_active: true,
                                 user_id: owner.id)
      repository.save(today_offer)
      today_offer
    end

    let!(:thirty_day_offer) do
      thirty_day_offer = JobOffer.new(title: 'a title',
                                      updated_on: Date.today - 45,
                                      is_active: true,
                                      user_id: owner.id)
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
end
