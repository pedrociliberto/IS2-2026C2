require 'spec_helper'

describe Applicant do
  let(:applicant) { described_class.new('John', 'Doe', 'applicant@test.com', Date.new(1970, 1, 1)) }

  describe 'valid?' do
    it 'should be invalid when email is blank' do
      check_validation(:email, 'Email is invalid') do
        described_class.new('John', 'Doe', nil, Date.new(1970, 1, 1))
      end
    end

    it 'should be invalid when applicant first name is blank' do
      check_validation(:first_name, "First name can't be blank") do
        described_class.new(nil, 'Doe', 'applicant@test.com', Date.new(1970, 1, 1))
      end
    end

    it 'should be invalid when applicant last name is blank' do
      check_validation(:last_name, "Last name can't be blank") do
        described_class.new('John', nil, 'applicant@test.com', Date.new(1970, 1, 1))
      end
    end

    it 'should be invalid when applicant birthdate is blank' do
      check_validation(:birthdate, "Birthdate can't be blank") do
        described_class.new('John', 'Doe', 'applicant@test.com', nil)
      end
    end

    it 'should be invalid when email does not have a valid format' do
      check_validation(:email, 'Email is invalid') do
        described_class.new('John', 'Doe', 'applicant@test', Date.new(1970, 1, 1))
      end
    end
  end

  describe 'new' do
    it 'should be valid when all required fields are provided' do
      applicant = described_class.new('John', 'Doe', 'applicant@test.com', Date.new(1970, 1, 1))
      expect(applicant).to be_valid
    end
  end

  describe '==' do
    it 'should be equal to applicant with same fields' do
      another_applicant = described_class.new('John', 'Doe', 'applicant@test.com', Date.new(1970, 1, 1))
      expect(applicant).to eq(another_applicant)
    end

    it 'should not be equal to job applicant with different fields' do
      another_applicant = described_class.new('Alan', 'Turing', 'applicant@test.com', Date.new(1970, 1, 1))
      expect(applicant).not_to eq(another_applicant)
    end
  end
end
