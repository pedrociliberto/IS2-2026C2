require 'spec_helper'
require_relative '../doubles/mock_repository'

describe JobVacancySystem do
  let(:owner) { User.new(name: 'Alan', email: 'alan@turing.com', crypted_password: 'secure_pwd') }
  let(:job_offer_repository) { MockRepository.new }
  let(:job_application_repository) { MockRepository.new }
  let(:system) { described_class.new(job_offer_repository, job_application_repository) }
  let(:job_offer) { JobOffer.new(id: 1, title: 'Web Programmer', location: 'a nice job', description: 'a nice job') }

  it 'applies to a job offer with all required fields' do
    job_offer.owner = owner
    job_offer_repository.save(job_offer)
    job_application = system.apply_to_job_offer('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    expected_job_application = JobApplication.new('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), job_offer)
    expect(job_application).to eq(expected_job_application)
  end

  xit 'raises an error when applying to a job offer with missing required fields' do
    job_offer.owner = owner
    job_offer_repository.save(job_offer)
    expect do
      system.apply_to_job_offer('John', nil, 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    end.to raise_error(ActiveModel::ValidationError)
  end
end
