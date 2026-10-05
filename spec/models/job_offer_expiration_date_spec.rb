require 'spec_helper'

describe JobOfferExpirationDate do
  it 'should be created with a future expiration date' do
    current_date = Date.new(2026, 1, 1)
    expiration_date = Date.new(2026, 1, 10)
    expect { described_class.new(expiration_date, current_date) }.not_to raise_error
  end
end
