require 'spec_helper'

describe JobApplication do
  let(:job_offer) { JobOffer.new(title: 'a title') }
  let(:job_application) { described_class.new('John', 'Doe', 'applicant@test.com', Date.new(1970, 1, 1), job_offer) }

  describe 'valid?' do
    it 'should be invalid when email is blank' do
      check_validation(:applicant_email, 'Applicant email is invalid') do
        described_class.create_for('John', 'Doe', nil, Date.new(1970, 1, 1), job_offer)
      end
    end

    it 'should be invalid when offer is blank' do
      check_validation(:job_offer, "Job offer can't be blank") do
        described_class.create_for('John', 'Doe', 'applicant@test.com', Date.new(1970, 1, 1), nil)
      end
    end

    it 'should be invalid when applicant first name is blank' do
      check_validation(:applicant_first_name, "Applicant first name can't be blank") do
        described_class.create_for(nil, 'Doe', 'applicant@test.com', Date.new(1970, 1, 1), job_offer)
      end
    end

    it 'should be invalid when applicant last name is blank' do
      check_validation(:applicant_last_name, "Applicant last name can't be blank") do
        described_class.create_for('John', nil, 'applicant@test.com', Date.new(1970, 1, 1), job_offer)
      end
    end

    it 'should be invalid when applicant birthdate is blank' do
      check_validation(:applicant_birthdate, "Applicant birthdate can't be blank") do
        described_class.create_for('John', 'Doe', 'applicant@test.com', nil, job_offer)
      end
    end

    it 'should be invalid when email does not have a valid format' do
      check_validation(:applicant_email, 'Applicant email is invalid') do
        described_class.create_for('John', 'Doe', 'applicant@test', Date.new(1970, 1, 1), job_offer)
      end
    end
  end

  describe 'create_for' do
    it 'should set applicant_email' do
      email = 'applicant@test.com'
      ja = described_class.create_for('John', 'Doe', email, Date.new(1970, 1, 1), job_offer)
      expect(ja.applicant_email).to eq(email)
    end

    it 'should set job_offer' do
      offer = job_offer
      ja = described_class.create_for('John', 'Doe', 'applicant@test.com', Date.new(1970, 1, 1), offer)
      expect(ja.job_offer).to eq(offer)
    end
  end

  describe 'process' do
    it 'should deliver contact info notification' do
      expect(JobVacancy::App).to receive(:deliver).with(:notification, :contact_info_email, job_application)
      job_application.process
    end
  end

  describe '==' do
    it 'should be equal to job application with same fields' do
      another_job_application = described_class.new('John', 'Doe', 'applicant@test.com', Date.new(1970, 1, 1),
                                                    job_offer)
      expect(job_application).to eq(another_job_application)
    end

    it 'should not be equal to job application with different fields' do
      another_job_application = described_class.new('Alan', 'Turing', 'applicant@test.com', Date.new(1970, 1, 1),
                                                    job_offer)
      expect(job_application).not_to eq(another_job_application)
    end
  end
end
