require 'spec_helper'
require_relative '../doubles/mock_repository'
require_relative '../doubles/fixed_date_provider'
require_relative '../../app/errors/job_vacancy_system_errors'
require_relative '../../app/errors/applicant_errors'
require_relative '../../app/errors/job_offer_errors'
require_relative '../../app/errors/job_application_errors'
require_relative '../doubles/mock_password_generator'

describe JobVacancySystem do
  subject(:system) do
    described_class.new(job_offer_repository, MockRepository.new, MockRepository.new, provider, mailer)
  end

  let(:provider) { FixedDateProvider.new(Date.new(2026, 1, 1)) }
  let(:job_offer_repository) { MockRepository.new }
  let(:mailer) do
    instance_double(MailerAdapter, send_contact_info_email: true, send_inquiry_email: true,
                                   send_password_recovery_email: nil)
  end
  let(:owner) { User.register_with_strong_password('Alan', 'alan@turing.com', 'Securepwd5') }
  let!(:job_offer) do
    details = JobOfferDetails.new(owner, 'Web Programmer', 'a nice job', 'a nice job', 5)
    job_offer = JobOffer.new(details, Date.new(2026, 10, 1), Date.new(2026, 1, 1), nil, 1)
    job_offer_repository.save(job_offer)
    job_offer
  end

  it 'creates a job offer with all required fields' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 5, Date.new(2026, 10, 1), owner)
    created_job_offer = system.create_job_offer(parameters)
    expect(created_job_offer).to eq(job_offer)
  end

  it 'raises an error when the required experience is a negative number' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', -5, Date.new(2026, 10, 1), owner)
    expect do
      system.create_job_offer(parameters)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'raises an error when the required experience is a decimal number' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 5.5, Date.new(2026, 10, 1), owner)
    expect do
      system.create_job_offer(parameters)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'raises an error when the required experience is not a number' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 'five', Date.new(2026, 10, 1),
                                        owner)
    expect do
      system.create_job_offer(parameters)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'raises an error when the required experience is greater than 40 years' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 41, Date.new(2026, 10, 1), owner)
    expect do
      system.create_job_offer(parameters)
    end.to raise_error(MustBeLowerThanThresholdError, "Can't be greater than 40 years")
  end

  it 'creates a job offer when the required experience is exactly 40 years' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 40, Date.new(2026, 10, 1), owner)
    expect do
      system.create_job_offer(parameters)
    end.not_to raise_error
  end

  it 'creates a job offer when the required experience is not filled' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', nil, Date.new(2026, 10, 1), owner)
    new_job_offer = system.create_job_offer(parameters)
    expect(new_job_offer.experience).to eq(JobOfferExperience.new(0))
  end

  it 'creates a job offer with a future expiration date' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 5, Date.new(2026, 10, 1), owner)
    new_job_offer = system.create_job_offer(parameters)
    expect(new_job_offer.expiration_date).to eq(Date.new(2026, 10, 1))
  end

  it 'creates a job offer with tomorrow as expiration date' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 5, Date.new(2026, 1, 2), owner)
    new_job_offer = system.create_job_offer(parameters)
    expect(new_job_offer.expiration_date).to eq(Date.new(2026, 1, 2))
  end

  it 'raises an error when creating a job offer with an expiration date in the past' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 5, Date.new(2025, 9, 20), owner)
    expect do
      system.create_job_offer(parameters)
    end.to raise_error(ExpirationDateInPastError, 'Must be a date after today')
  end

  it 'raises an error when creating a job offer with an expiration date of today' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 5, Date.new(2026, 1, 1), owner)
    expect do
      system.create_job_offer(parameters)
    end.to raise_error(ExpirationDateInPastError, 'Must be a date after today')
  end

  it 'raises an error when creating a job offer without an expiration date' do
    parameters = JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 5, nil, owner)
    expect do
      system.create_job_offer(parameters)
    end.to raise_error(ActiveModel::ValidationError)
  end

  it 'applies to a job offer with all required fields' do
    job_application = system.apply_to_job_offer('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    expected_job_application = JobApplication.new(Applicant.new('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), \
                                                                Date.new(2026, 1, 1)), job_offer, Date.new(2026, 1, 1))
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

  describe 'when applying to an expired job offer' do
    def create_expired_job_offer
      provider.fix_current_date(Date.new(2025, 7, 1))
      system.create_job_offer(JobOfferParameters.new('Web Programmer', 'a nice job', 'a nice job', 5,
                                                     Date.new(2025, 9, 1), owner))
    end

    it 'raises an error when applying to an expired job offer' do
      offer = create_expired_job_offer
      provider.fix_current_date(Date.new(2026, 1, 1))

      expect { system.apply_to_job_offer('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), offer.id) }
        .to raise_error(ExpiredJobOfferError, 'This offer has expired. You can no longer apply to it.')
    end
  end

  it 'applies correctly when applying on the expiration date of a job offer' do
    provider.fix_current_date(Date.new(2026, 10, 1))
    job_application = system.apply_to_job_offer('John', 'Doe', 'jdoe@fi.uba.ar', Date.new(1970, 1, 1), 1)
    expect(job_application).to be_valid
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

  it 'registers a user with valid parameters' do
    user = system.register_user('John Doe', 'johndoe@example.com', 'Password123')

    expect(user).to have_attributes(name: 'John Doe', email: 'johndoe@example.com')
    expect(user.has_password?('Password123')).to be true
  end

  it 'does not register a user with a password shorter than 10 characters' do
    expect { system.register_user('John Doe', 'johndoe@example.com', 'Pass123') }
      .to raise_error(PasswordError)
  end

  it 'does not register a user with a password without uppercase letters' do
    expect { system.register_user('John Doe', 'johndoe@example.com', 'password123') }
      .to raise_error(PasswordError)
  end

  it 'does not register a user with a password without digits' do
    expect { system.register_user('John Doe', 'johndoe@example.com', 'PasswordABC') }
      .to raise_error(PasswordError)
  end

  it 'sends the inquiry to the owner of the job offer' do
    expect(mailer).to receive(:send_inquiry_email).with(job_offer, an_instance_of(JobOfferInquiry))
    system.inquire(1, 'Juan', 'Allegri', 'juan.allegri@gmail.com', 'Is the position remote?')
  end

  it 'sends a recovery password email for a registered user' do
    system.register_user('John Doe', 'johndoe@example.com', 'Password123')
    expect(mailer).to receive(:send_password_recovery_email).with(an_instance_of(User), an_instance_of(String))
    system.recover_password('johndoe@example.com', MockPasswordGenerator.new)
  end

  it 'sets a temporary password for a registered user' do
    user = system.register_user('John Doe', 'johndoe@example.com', 'Password123')
    mock_password_generator = MockPasswordGenerator.new
    system.recover_password('johndoe@example.com', mock_password_generator)
    expect(user.has_password?(mock_password_generator.mock_password)).to be true
  end

  it 'edits the name of a registered user' do
    user = system.register_user('John Doe', 'johndoe@example.com', 'Password123')
    edited_user = system.edit_user_profile(user.id, 'Kent Beck', nil)
    expect(edited_user.name).to eq('Kent Beck')
  end

  it 'edits the password of a registered user' do
    user = system.register_user('John Doe', 'johndoe@example.com', 'Password123')
    edited_user = system.edit_user_profile(user.id, 'John Doe', 'Largepassword1')
    expect(edited_user).to have_password('Largepassword1')
  end

  it 'raises an error and keeps the previous data when the name is empty' do
    user = system.register_user('John Doe', 'johndoe@example.com', 'Password123')
    expect { system.edit_user_profile(user.id, '', 'Largepassword1') }.to raise_error(ActiveModel::ValidationError)
    expect(user.name).to eq('John Doe')
    expect(user).to have_password('Password123')
  end

  it 'raises an error and keeps the previous data when the new password is weak' do
    user = system.register_user('John Doe', 'johndoe@example.com', 'Password123')
    expect { system.edit_user_profile(user.id, 'Kent Beck', 'Pass12') }.to raise_error(PasswordError)
    expect(user.name).to eq('John Doe')
    expect(user).to have_password('Password123')
  end

  it 'validates two matching passwords' do
    expect(system.passwords_match?('Password123', 'Password123')).to be true
  end

  describe 'active job offers' do
    def active_offer_expiring_on(date)
      details = JobOfferDetails.new(owner, 'Ruby Dev', 'caba', 'nice job', 0)
      job_offer_repository.save(JobOffer.new(details, date, Date.new(2026, 1, 1), true))
    end

    it 'returns an active offer on its expiration date' do
      offer = active_offer_expiring_on(Date.new(2026, 1, 10))
      system.date_provider = FixedDateProvider.new(Date.new(2026, 1, 10))
      expect(system.active_job_offers).to include(offer)
    end

    it 'does not return an active offer after its expiration date' do
      offer = active_offer_expiring_on(Date.new(2026, 1, 10))
      system.date_provider = FixedDateProvider.new(Date.new(2026, 1, 11))
      expect(system.active_job_offers).not_to include(offer)
    end

    it 'deactivates an active offer after its expiration date' do
      offer = active_offer_expiring_on(Date.new(2026, 1, 10))
      system.date_provider = FixedDateProvider.new(Date.new(2026, 1, 11))
      system.active_job_offers
      expect(offer.is_active).to be false
    end

    it 'does not find an offer by title after its expiration date' do
      offer = active_offer_expiring_on(Date.new(2026, 1, 10))
      system.date_provider = FixedDateProvider.new(Date.new(2026, 1, 11))
      expect(system.search_active_not_expired_job_offers('Ruby')).not_to include(offer)
    end
  end
end
