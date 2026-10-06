require 'spec_helper'

describe JobOfferExpirationDate do
  let(:job_offer_expiration_date) { described_class.new(Date.new(2026, 1, 10), Date.new(2026, 1, 1)) }
  let(:current_date) { Date.new(2026, 1, 1) }
  let(:expiration_date) { Date.new(2026, 1, 10) }

  it 'should be created with a future expiration date' do
    expect { described_class.new(expiration_date, current_date) }.not_to raise_error
  end

  it 'should be created with tomorrow as expiration date' do
    expect { described_class.new(Date.new(2026, 1, 2), current_date) }.not_to raise_error
  end

  it 'should raise an error when created with an expiration date in the past' do
    expect do
      described_class.new(Date.new(2025, 9, 20), current_date)
    end.to raise_error(ExpirationDateInPastError, 'Must be a date after today')
  end

  it 'should raise an error when created with today as expiration date' do
    expect do
      described_class.new(Date.new(2026, 1, 1), current_date)
    end.to raise_error(ExpirationDateInPastError, 'Must be a date after today')
  end

  it 'expiration date should be nil when created without it' do
    job_offer_expiration_date = described_class.new(nil, current_date)
    expect(job_offer_expiration_date.expiration_date).to be_nil
  end
end
