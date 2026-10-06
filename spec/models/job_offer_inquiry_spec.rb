require 'spec_helper'

describe JobOfferInquiry do
  it 'is created when all fields are filled' do
    inquiry = described_class.new('Juan', 'Allegri', 'juan.allegri@gmail.com', 'Is the position remote?')
    expect(inquiry).to have_attributes(name: 'Juan', last_name: 'Allegri', email: 'juan.allegri@gmail.com')
  end
end
