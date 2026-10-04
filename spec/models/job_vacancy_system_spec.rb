require 'spec_helper'
require_relative '../doubles/mock_repository'
require_relative '../doubles/fixed_date_provider'
require_relative '../../app/errors/job_vacancy_system_errors'
require_relative '../../app/errors/applicant_errors'
require_relative '../../app/errors/job_offer_errors'

describe JobVacancySystem do
  let(:provider) { FixedDateProvider.new(Date.new(2026, 1, 1)) }
  let(:job_offer_repository) { MockRepository.new }
  let(:system) do
    mailer = instance_double(MailerAdapter, send_contact_info_email: true)
    described_class.new(job_offer_repository, MockRepository.new, MockRepository.new, provider, mailer)
  end
  let(:owner) { User.new(name: 'Alan', email: 'alan@turing.com', crypted_password: 'secure_pwd') }
  let!(:job_offer) do
    details = JobOfferDetails.new(owner, 'Web Programmer', 'a nice job', 'a nice job', 5)
    job_offer = JobOffer.new(details, nil, 1)
    job_offer_repository.save(job_offer)
    job_offer
  end

  it 'creates a job offer with all required fields' do
    created_job_offer = system.create_job_offer('Web Programmer', 'a nice job', 'a nice job', 5, owner)
    expect(created_job_offer).to eq(job_offer)
  end

  it 'raises an error when the required experience is a negative number' do
    expect do
      system.create_job_offer('Web Programmer', 'a nice job', 'a nice job', -5, owner)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'raises an error when the required experience is a decimal number' do
    expect do
      system.create_job_offer('Web Programmer', 'a nice job', 'a nice job', 5.5, owner)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'raises an error when the required experience is not a number' do
    expect do
      system.create_job_offer('Web Programmer', 'a nice job', 'a nice job', 'five', owner)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'raises an error when the required experience is greater than 40 years' do
    expect do
      system.create_job_offer('Web Programmer', 'a nice job', 'a nice job', 41, owner)
    end.to raise_error(MustBeLowerThanThresholdError, "Can't be greater than 40 years")
  end

  it 'creates a job offer when the required experience is exactly 40 years' do
    expect do
      system.create_job_offer('Web Programmer', 'a nice job', 'a nice job', 40, owner)
    end.not_to raise_error
  end

  it 'creates a job offer when the required experience is not filled' do
    new_job_offer = system.create_job_offer('Web Programmer', 'a nice job', 'a nice job', nil, owner)
    expect(new_job_offer.experience).to eq(JobOfferExperience.new(0))
  end

  it 'applies to a job offer with all required fields' do
    job_application = system.apply_to_job_offer('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    expected_job_application = JobApplication.new(
      Applicant.new('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), Date.new(2026, 1, 1)), job_offer
    )
    expect(job_application).to eq(expected_job_application)
  end

  it 'raises an error when applying to a job offer with missing required fields' do
    expect do
      system.apply_to_job_offer('John', nil, 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    end.to raise_error(ActiveModel::ValidationError)
  end

  it 'raises an error when applying to the same offer with the same email twice' do
    system.apply_to_job_offer('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    expect do
      system.apply_to_job_offer('Alan', 'Turing', 'jdoe@fi.uba.ar', Date.new(1912, 6, 23), 1)
    end.to raise_error(ApplicationAlreadyExistsError, 'Already applied with this email')
  end

  it 'raises an error when applying to the same offer with the same email twice with different case' do
    system.apply_to_job_offer('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    expect do
      system.apply_to_job_offer('John', 'Doe', 'JdoE@fi.UBA.ar', Date.new(1970, 1, 1), 1)
    end.to raise_error(ApplicationAlreadyExistsError, 'Already applied with this email')
  end

  it 'applies correctly when the applicant is at least 18 years old' do
    provider.fix_current_date(Date.new(2026, 1, 1))
    job_application = system.apply_to_job_offer('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    expect(job_application).to be_valid
  end

  it 'does not apply correctly when the applicant is less than 18 years old' do
    provider.fix_current_date(Date.new(1980, 1, 1))
    expect do
      system.apply_to_job_offer('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    end.to raise_error(ApplicantIsUnderAgeError, 'Must be at least 18 years old to apply')
  end

  it 'obtains no applicants for a job offer when there are no applicants' do
    applicants = system.applicants_for_job_offer(1)
    expect(applicants).to be_empty
  end

  it 'obtains the applicants for a job offer when there are applicants' do
    system.apply_to_job_offer('Joe', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    system.apply_to_job_offer('Alan', 'Turing', 'aturing@fi.uba.ar', Date.new(1912, 6, 23), 1)
    applicants = system.applicants_for_job_offer(1)
    expect(applicants.map(&:email)).to include('jdoe@fi.uba.ar')
    expect(applicants.map(&:email)).to include('aturing@fi.uba.ar')
  end

  it 'obtains a job offer given its id' do
    recovered_offer = system.rescue_job_offer(1)
    expect(recovered_offer).to eq(job_offer)
  end

  it 'deletes a job offer and its applications' do
    system.apply_to_job_offer('Joe', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    system.delete_job_offer(1)

    expect(system.rescue_job_offer(1)).to be_nil
    expect(system.applicants_for_job_offer(1)).to be_empty
  end

  it 'registers a user with valid data' do
    user = system.register_user(name: 'John Doe', email: 'johndoe@example.com', password: 'Password123')

    expect(user).to have_attributes(name: 'John Doe', email: 'johndoe@example.com')
    expect(user.has_password?('Password123')).to be true
  end

  it 'does not register a user with a password shorter than 10 characters' do
    expect { system.register_user(name: 'John Doe', email: 'johndoe@example.com', password: 'Pass123') }
      .to raise_error(PasswordError)
  end

  it 'does not register a user with a password without uppercase letters' do
    expect { system.register_user(name: 'John Doe', email: 'johndoe@example.com', password: 'password123') }
      .to raise_error(PasswordError)
  end

  it 'does not register a user with a password without digits' do
    expect { system.register_user(name: 'John Doe', email: 'johndoe@example.com', password: 'PasswordABC') }
      .to raise_error(PasswordError)
  end
end
