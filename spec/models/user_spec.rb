require 'spec_helper'
require_relative '../doubles/mock_password_generator'

describe User do
  subject(:user) { described_class.register_with_strong_password('John', 'john@doe.com', 'Large_password1') }

  describe 'model' do
    it { is_expected.to respond_to(:id) }
    it { is_expected.to respond_to(:name) }
    it { is_expected.to respond_to(:crypted_password) }
    it { is_expected.to respond_to(:email) }
  end

  describe 'valid?' do
    it 'should be false when name is blank' do
      expect { described_class.register_with_strong_password('', 'john@doe.com', 'Large_password1') }
        .to raise_error(ActiveModel::ValidationError) { |e| expect(e.model.errors).to have_key(:name) }
    end

    it 'should be invalid when email is not valid' do
      expect { described_class.register_with_strong_password('John Doe', 'john', 'Large_password1') }
        .to raise_error(ActiveModel::ValidationError) { |e| expect(e.model.errors).to have_key(:email) }
    end

    it 'should be invalid when password is blank' do
      expect { described_class.register_with_strong_password('John Doe', 'john@doe.com', '') }
        .to raise_error(PasswordError)
    end

    it 'should be valid when all fields are valid' do
      expect { described_class.register_with_strong_password('John Doe', 'john@doe.com', 'Large_password1') }
        .not_to raise_error
    end
  end

  describe 'password validation' do
    it "should raise error if password's length is less than 10" do
      expect { described_class.register_with_strong_password('John Doe', 'john@doe.com', 'Short1') }
        .to raise_error(PasswordError)
    end

    it 'should raise error if password has no uppercase letters' do
      expect { described_class.register_with_strong_password('John Doe', 'john@doe.com', 'longpassword12') }
        .to raise_error(PasswordError)
    end

    it 'should raise error if password has no numbers' do
      expect { described_class.register_with_strong_password('John Doe', 'john@doe.com', 'Longpassword') }
        .to raise_error(PasswordError)
    end
  end

  describe 'has password?' do
    let(:password) { 'Large_password1' }
    let(:user) do
      described_class.register_with_strong_password('John Doe', 'john.doe@someplace.com', password)
    end

    it 'should return false when password do not match' do
      expect(user).not_to have_password('invalid')
    end

    it 'should return true when password do  match' do
      expect(user).to have_password(password)
    end
  end

  describe 'establishes a temporary password' do
    let(:mailer) { instance_double(MailerAdapter, send_password_recovery_email: nil) }
    let(:password_generator) { MockPasswordGenerator.new }

    it 'should set a secure temporary password' do
      user.establish_temporary_password(mailer, password_generator)
      expect(user.has_password?(password_generator.mock_password)).to be true
    end

    it 'should send an email with the temporary password' do
      expect(mailer).to receive(:send_password_recovery_email).with(user, password_generator.mock_password)
      user.establish_temporary_password(mailer, password_generator)
    end
  end

  describe 'update_profile' do
    let(:user) do
      described_class.register_with_strong_password('John Doe', 'john@doe.com', 'Large_password1').tap { |u| u.id = 1 }
    end

    it 'updates the name and keeps the password when no new password is given' do
      user.update_profile('Kent Beck', nil)
      expect(user.name).to eq('Kent Beck')
      expect(user).to have_password('Large_password1')
    end

    it 'updates the password and keeps the name when name remains the same' do
      user.update_profile('John Doe', 'New_password1')
      expect(user.name).to eq('John Doe')
      expect(user).to have_password('New_password1')
    end

    it 'raises a validation error and keeps the previous data when the name is empty' do
      expect { user.update_profile('', 'New_password1') }.to raise_error(ActiveModel::ValidationError)
      expect(user.name).to eq('John Doe')
      expect(user).to have_password('Large_password1')
    end

    it 'raises a password error and keeps the previous data when the new password is weak' do
      expect { user.update_profile('Kent Beck', 'Pass12') }.to raise_error(PasswordError)
      expect(user.name).to eq('John Doe')
      expect(user).to have_password('Large_password1')
    end

  end
end
