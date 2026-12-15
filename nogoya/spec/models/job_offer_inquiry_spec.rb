require 'spec_helper'

describe JobOfferInquiry do
  let(:owner) { User.register_with_strong_password('Alan', 'alan@turing.com', 'Large_password1') }
  let(:job_offer) do
    JobOffer.new(JobOfferDetails.new(owner, 'a title'), Date.new(2026, 1, 10), Date.new(2026, 1, 1), true)
  end
  let(:inquiry) do
    described_class.new(job_offer, 'Juan', 'Allegri', 'juan.allegri@gmail.com', 'Is the position remote?')
  end

  it 'is created when all fields are filled' do
    expect(inquiry).to have_attributes(name: 'Juan', last_name: 'Allegri', email: 'juan.allegri@gmail.com')
  end

  describe 'process' do
    it 'should deliver the inquiry to the job offer owner' do
      mailer = instance_double(MailerAdapter)
      expect(mailer).to receive(:send_inquiry_email).with(job_offer, inquiry)
      inquiry.process(mailer)
    end
  end

  it 'is invalid when name is blank' do
    check_validation(:name, "Name can't be blank") do
      described_class.new(job_offer, '', 'Allegri', 'juan.allegri@gmail.com', 'Is the position remote?')
    end
  end

  it 'is invalid when last name is blank' do
    check_validation(:last_name, "Last name can't be blank") do
      described_class.new(job_offer, 'Juan', '', 'juan.allegri@gmail.com', 'Is the position remote?')
    end
  end

  it 'is invalid when email is blank' do
    check_validation(:email, "Email can't be blank") do
      described_class.new(job_offer, 'Juan', 'Allegri', '', 'Is the position remote?')
    end
  end

  it 'is invalid when description is blank' do
    check_validation(:description, "Description can't be blank") do
      described_class.new(job_offer, 'Juan', 'Allegri', 'juan.allegri@gmail.com', '')
    end
  end

  it 'is invalid when description is longer than 500 characters' do
    check_validation(:description, 'Description cannot be longer than 500 characters') do
      described_class.new(job_offer, 'Juan', 'Allegri', 'juan.allegri@gmail.com', 'a' * 501)
    end
  end

  it 'is invalid when description has only white-space characters' do
    check_validation(:description, "Description can't be blank") do
      described_class.new(job_offer, 'Juan', 'Allegri', 'juan.allegri@gmail.com', ' ' * 250)
    end
  end
end
