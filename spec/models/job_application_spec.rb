require 'spec_helper'

describe JobApplication do
  let(:applicant) { Applicant.new('John', 'Doe', 'applicant@test.com', Date.new(1970, 1, 1), Date.new(2026, 1, 1)) }
  let(:owner) { User.register_with_strong_password('Alan', 'alan@turing.com', 'Large_password1') }
  let(:job_offer) do
    JobOffer.new(JobOfferDetails.new(owner, 'a title'), Date.new(2026, 1, 10), Date.new(2026, 1, 1), true)
  end
  let(:current_date) { Date.new(2026, 1, 1) }
  let(:job_application) { described_class.new(applicant, job_offer, current_date) }

  describe 'valid?' do
    it 'should be invalid when applicant is blank' do
      check_validation(:applicant, "Applicant can't be blank") do
        described_class.new(nil, job_offer, current_date)
      end
    end

    it 'should be invalid when offer is blank' do
      check_validation(:job_offer, "Job offer can't be blank") do
        described_class.new(applicant, nil, current_date)
      end
    end
  end

  describe 'new' do
    it 'should be valid when all required fields are provided' do
      job_application = described_class.new(applicant, job_offer, current_date)
      expect(job_application).to be_valid
    end

    it 'should be invalid when job offer is expired' do
      expired_job_offer = JobOffer.new(JobOfferDetails.new(owner, 'a title'), Date.new(2025, 1, 2),
                                       Date.new(2025, 1, 1))
      expect { described_class.new(applicant, expired_job_offer, current_date) }.to \
        raise_error(ExpiredJobOfferError, 'This offer has expired. You can no longer apply to it.')
    end

    it 'should be valid when job offer is expiring today' do
      expiring_today_job_offer = JobOffer.new(JobOfferDetails.new(owner, 'a title'), Date.new(2026, 1, 1),
                                              Date.new(2025, 1, 1))
      expect { described_class.new(applicant, expiring_today_job_offer, current_date) }.not_to raise_error
    end
  end

  describe 'process' do
    it 'should deliver contact info notification' do
      mailer = instance_double(MailerAdapter)
      expect(mailer).to receive(:send_contact_info_email).with(job_application.applicant.email,
                                                               job_application.job_offer)
      job_application.process(mailer)
    end
  end

  describe '==' do
    it 'should be equal to job application with same fields' do
      another_job_application = described_class.new(applicant, job_offer, current_date)
      expect(job_application).to eq(another_job_application)
    end

    it 'should not be equal to job application with different fields' do
      another_applicant = Applicant.new('Alan', 'Turing', 'applicant@test.com', Date.new(1970, 1, 1),
                                        current_date)
      another_job_application = described_class.new(another_applicant, job_offer, current_date)
      expect(job_application).not_to eq(another_job_application)
    end
  end
end
