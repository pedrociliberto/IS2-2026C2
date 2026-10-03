require 'spec_helper'

describe JobOffer do
  let(:job_offer) do
    described_class.new(title: 'Web Programmers', location: 'New York', description: 'WP New Work', is_active: true,
                        user_id: 1)
  end

  describe 'valid?' do
    it 'should be invalid when title is blank' do
      check_validation(:title, "Title can't be blank") do
        described_class.new(location: 'a location')
      end
    end

    it 'should be valid when title is not blank' do
      job_offer = described_class.new(title: 'a title')
      expect(job_offer).to be_valid
    end
  end

  describe '==' do
    it 'should be equal to job offer with same fields' do
      data = { title: 'Web Programmers', location: 'New York', description: 'WP New Work', is_active: true, user_id: 1 }
      another_job_offer = described_class.new(data)
      expect(job_offer).to eq(another_job_offer)
    end

    it 'should not be equal to job offer with different fields' do
      data = { title: 'Web Programmers', location: 'Buenos Aires', description: 'WP New Work', is_active: false,
               user_id: 1 }
      another_job_offer = described_class.new(data)
      expect(job_offer).not_to eq(another_job_offer)
    end
  end

  it 'should be invalid when required experience is negative' do
    data = { title: 'Web Programmers', location: 'New York', description: 'WP New Work', is_active: true,
             user_id: 1, experience: -5 }
    expect do
      described_class.new(data)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'should be invalid when required experience is decimal' do
    data = { title: 'Web Programmers', location: 'New York', description: 'WP New Work', is_active: true,
             user_id: 1, experience: 5.5 }
    expect do
      described_class.new(data)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'should be invalid when required experience is not a number' do
    data = { title: 'Web Programmers', location: 'New York', description: 'WP New Work', is_active: true,
             user_id: 1, experience: 'five' }
    expect do
      described_class.new(data)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'should be invalid when required experience is greater than 40 years' do
    data = { title: 'Web Programmers', location: 'New York', description: 'WP New Work', is_active: true,
             user_id: 1, experience: 41 }
    expect do
      described_class.new(data)
    end.to raise_error(MustBeLowerThanThresholdError, "Can't be greater than 40 years")
  end

  it 'should be valid when required experience is exactly 40 years' do
    data = { title: 'Web Programmers', location: 'New York', description: 'WP New Work', is_active: true,
             user_id: 1, experience: 40 }
    expect do
      described_class.new(data)
    end.not_to raise_error
  end

  it 'should be valid when required experience is not filled' do
    data = { title: 'Web Programmers', location: 'New York', description: 'WP New Work', is_active: true,
             user_id: 1 }
    job_offer = described_class.new(data)
    expect(job_offer.experience).to eq(JobOfferExperience.new(0))
  end

  it 'should return the required years of experience' do
    data = { title: 'Web Programmers', location: 'New York', description: 'WP New Work', is_active: true,
             user_id: 1, experience: 5 }
    job_offer = described_class.new(data)
    expect(job_offer.required_experience).to eq(5)
  end
end
