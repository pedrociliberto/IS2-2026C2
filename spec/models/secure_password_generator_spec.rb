require 'spec_helper'

describe SecurePasswordGenerator do
  let(:generator) { described_class.new }

  it 'should generate a random secure password' do
    generated_password = generator.generate_secure_password
    expect(generated_password).to be_a(String)
    expect(generated_password).to match(/\A(?=.*[A-Z])(?=.*[0-9]).{10,}\z/)
  end
end
