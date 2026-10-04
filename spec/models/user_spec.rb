require 'spec_helper'

describe User do
  subject(:user) { described_class.new(name: 'John', email: 'john@doe.com', password: 'Large_password1') }

  describe 'model' do
    it { is_expected.to respond_to(:id) }
    it { is_expected.to respond_to(:name) }
    it { is_expected.to respond_to(:crypted_password) }
    it { is_expected.to respond_to(:email) }
  end

  describe 'valid?' do
    it 'should be false when name is blank' do
      expect { described_class.new(email: 'john.doe@someplace.com', password: 'Large_password1') }
        .to raise_error(ActiveModel::ValidationError) { |e| expect(e.model.errors).to have_key(:name) }
    end

    it 'should be invalid when email is not valid' do
      expect { described_class.new(name: 'John Doe', email: 'john', password: 'Large_password1') }
        .to raise_error(ActiveModel::ValidationError) { |e| expect(e.model.errors).to have_key(:email) }
    end

    it 'should be invalid when password is blank' do
      expect { described_class.new(name: 'John Doe', email: 'john@doe.com') }
        .to raise_error(ActiveModel::ValidationError) { |e| expect(e.model.errors).to have_key(:crypted_password) }
    end

    it 'should be valid when all fields are valid' do
      expect { described_class.new(name: 'John Doe', email: 'john@doe.com', password: 'Large_password1') }
        .not_to raise_error
    end
  end

  describe 'password validation' do
    it "should raise error if password's length is less than 10" do
      expect { described_class.new(name: 'John Doe', email: 'john@doe.com', password: 'Short1') }
        .to raise_error(PasswordError)
    end

    it 'should raise error if password has no uppercase letters' do
      expect { described_class.new(name: 'John Doe', email: 'john@doe.com', password: 'longpassword12') }
        .to raise_error(PasswordError)
    end

    it 'should raise error if password has no numbers' do
      expect { described_class.new(name: 'John Doe', email: 'john@doe.com', password: 'Longpassword') }
        .to raise_error(PasswordError)
    end
  end

  describe 'has password?' do
    let(:password) { 'Large_password1' }
    let(:user) do
      described_class.new(password:,
                          email: 'john.doe@someplace.com',
                          name: 'john doe')
    end

    it 'should return false when password do not match' do
      expect(user).not_to have_password('invalid')
    end

    it 'should return true when password do  match' do
      expect(user).to have_password(password)
    end
  end
end
