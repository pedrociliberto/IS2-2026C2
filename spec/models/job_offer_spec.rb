require 'spec_helper'

describe JobOffer do
  let(:owner) { User.register_with_strong_password('Alan', 'alan@turing.com', 'Securepwd5') }
  let(:details) { JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work') }
  let(:job_offer) { described_class.new(details, Date.new(2026, 1, 10), Date.new(2026, 1, 1), true) }

  describe 'valid?' do
    it 'should be invalid when title is blank' do
      check_validation(:title, "Title can't be blank") do
        described_class.new(JobOfferDetails.new(owner, nil, 'a location'), Date.new(2026, 1, 10), Date.new(2026, 1, 1),
                            true)
      end
    end

    it 'should be valid when title is not blank' do
      job_offer = described_class.new(JobOfferDetails.new(owner, 'a title'), Date.new(2026, 1, 10),
                                      Date.new(2026, 1, 1), true)
      expect(job_offer).to be_valid
    end
  end

  describe '==' do
    it 'should be equal to job offer with same fields' do
      another_details = JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work')
      another_job_offer = described_class.new(another_details, Date.new(2026, 1, 10), Date.new(2026, 1, 1), true)
      expect(job_offer).to eq(another_job_offer)
    end

    it 'should not be equal to job offer with different fields' do
      another_details = JobOfferDetails.new(owner, 'Web Programmers', 'Buenos Aires', 'WP New Work')
      another_job_offer = described_class.new(another_details, Date.new(2026, 1, 10), Date.new(2026, 1, 1), false)
      expect(job_offer).not_to eq(another_job_offer)
    end
  end

  it 'should be invalid when required experience is negative' do
    expect do
      described_class.new(JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', -5),
                          Date.new(2026, 1, 10), Date.new(2026, 1, 1))
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'should be invalid when required experience is decimal' do
    expect do
      described_class.new(JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', 5.5),
                          Date.new(2026, 1, 10), Date.new(2026, 1, 1))
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'should be invalid when required experience is not a number' do
    expect do
      described_class.new(JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', 'five'),
                          Date.new(2026, 1, 10), Date.new(2026, 1, 1))
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'should be invalid when required experience is greater than 40 years' do
    expect do
      described_class.new(JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', 41),
                          Date.new(2026, 1, 10), Date.new(2026, 1, 1))
    end.to raise_error(MustBeLowerThanThresholdError, "Can't be greater than 40 years")
  end

  it 'should be valid when required experience is exactly 40 years' do
    expect do
      described_class.new(JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', 40),
                          Date.new(2026, 1, 10), Date.new(2026, 1, 1))
    end.not_to raise_error
  end

  it 'should be valid when required experience is not filled' do
    details = JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work')
    job_offer = described_class.new(details, Date.new(2026, 1, 10), Date.new(2026, 1, 1))
    expect(job_offer.experience).to eq(JobOfferExperience.new(0))
  end

  it 'should return the required years of experience' do
    details = JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', 5)
    job_offer = described_class.new(details, Date.new(2026, 1, 10), Date.new(2026, 1, 1))
    expect(job_offer.required_experience).to eq(5)
  end

  it 'should be valid when created with a future expiration date' do
    details = JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', 5)
    expect do
      described_class.new(details, Date.new(2026, 1, 10), Date.new(2026, 1, 1))
    end.not_to raise_error
  end

  it 'should be valid when created with tomorrow as expiration date' do
    details = JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', 5)
    expect do
      described_class.new(details, Date.new(2026, 1, 2), Date.new(2026, 1, 1))
    end.not_to raise_error
  end

  it 'should be invalid when created with an expiration date in the past' do
    details = JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', 5)
    expect do
      described_class.new(details, Date.new(2025, 9, 20), Date.new(2026, 1, 1))
    end.to raise_error(ExpirationDateInPastError, 'Must be a date after today')
  end

  it 'should be invalid when created with an expiration date equal to today' do
    details = JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', 5)
    expect do
      described_class.new(details, Date.new(2026, 1, 1), Date.new(2026, 1, 1))
    end.to raise_error(ExpirationDateInPastError, 'Must be a date after today')
  end

  xit 'should be invalid when created without an expiration date' do
    details = JobOfferDetails.new(owner, 'Web Programmers', 'New York', 'WP New Work', 5)
    expect do
      described_class.new(details, nil, Date.new(2026, 1, 1))
    end.to raise_error(ActiveModel::ValidationError)
  end
end
