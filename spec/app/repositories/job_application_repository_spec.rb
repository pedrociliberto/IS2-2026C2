require 'integration_spec_helper'

describe JobApplicationRepository, :integration do
  let(:repository) { described_class.new(FixedDateProvider.new(Date.today)) }
  let(:user) do
    user = User.register_with_strong_password('Joe', 'joe@doe.com', 'Large_secure_pwd1')
    UserRepository.new.save(user)
    user
  end
  let(:job_offer) do
    job_offer = JobOffer.new(JobOfferDetails.new(user, 'a title'), Date.new(2026, 1, 10), Date.new(2026, 1, 1))
    JobOfferRepository.new.save(job_offer)
    job_offer
  end
  let(:applicant) { Applicant.new('John', 'Doe', 'applicant@test.com', Date.new(1970, 1, 1), Date.new(2026, 1, 1)) }
  let(:job_application) { JobApplication.new(applicant, job_offer, Date.new(2026, 1, 1)) }

  it 'should find by id' do
    repository.save(job_application)
    found_application = repository.find(job_application.id)

    expect(found_application).to eq(job_application)
    expect(found_application.id).to eq job_application.id
  end

  it 'should find by offer and email' do
    repository.save(job_application)
    found_application = repository.find_existing_application(job_application.job_offer,
                                                             job_application.applicant.email)

    expect(found_application).to eq(job_application)
    expect(found_application.id).to eq job_application.id
  end

  it 'should find by offer' do
    repository.save(job_application)
    found_applications = repository.find_by_job_offer(job_application.job_offer)
    expect(found_applications).to include(job_application)
  end
end
