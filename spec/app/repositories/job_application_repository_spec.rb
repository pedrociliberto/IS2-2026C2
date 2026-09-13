require 'integration_spec_helper'

describe JobApplicationRepository do
  let(:repository) { described_class.new }

  let(:user) do
    user = User.new(name: 'Joe', email: 'joe@doe.com', password: 'secure_pwd')
    UserRepository.new.save(user)
    user
  end

  let(:job_offer) do
    job_offer = JobOffer.new(title: 'a title', user_id: user.id)
    JobOfferRepository.new.save(job_offer)
    job_offer
  end

  let(:applicant) { Applicant.new('John', 'Doe', 'applicant@test.com', Date.new(1970, 1, 1), nil) }
  let(:job_application) { JobApplication.new(applicant, job_offer) }

  it 'should find by id' do
    repository.save(job_application)
    found_application = repository.find(job_application.id)

    expect(found_application).to eq(job_application)
    expect(found_application.id).to eq job_application.id
  end

  it 'should find by offer and email' do
    repository.save(job_application)
    found_application = repository.find_by_job_offer_and_email(job_application.job_offer,
                                                               job_application.applicant.email)

    expect(found_application).to eq(job_application)
    expect(found_application.id).to eq job_application.id
  end
end
