require 'spec_helper'

describe RealDateProvider do
  let(:provider) { described_class.new }

  it 'should retrieve the actual current date' do
    expect(provider.current_date).to eq(Date.today)
  end
end
