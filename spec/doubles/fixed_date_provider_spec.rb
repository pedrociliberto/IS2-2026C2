require 'spec_helper'
require_relative './fixed_date_provider'

describe FixedDateProvider do
  let(:provider) { described_class.new(Date.today) }

  it 'sets a valid date correctly' do
    provider.fix_current_date(Date.new(2026, 9, 5))
    expect(provider.current_date).to eq(Date.new(2026, 9, 5))
  end

  it 'raises an error when trying to set an invalid date' do
    expect do
      provider.fix_current_date('invalid_date')
    end.to raise_error(ArgumentError, 'Invalid date format')
  end
end
