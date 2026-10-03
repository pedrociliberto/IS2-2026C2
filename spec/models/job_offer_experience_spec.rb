require 'spec_helper'

describe JobOfferExperience do
  let(:experience) { described_class.new(5) }

  it 'should be created successfully when required experience is a natural number' do
    expect(experience.years).to eq(5)
  end

  it 'should be invalid when required experience is negative' do
    expect do
      described_class.new(-5)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'should be invalid when required experience is decimal' do
    expect do
      described_class.new(5.5)
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'should be invalid when required experience is not a number' do
    expect do
      described_class.new('five')
    end.to raise_error(MustBeNaturalNumberError, 'Must be a natural number')
  end

  it 'should be invalid when required experience is greater than 40 years' do
    expect do
      described_class.new(41)
    end.to raise_error(MustBeLowerThanThresholdError, "Can't be greater than 40 years")
  end

  it 'should be valid when required experience is exactly 40 years' do
    expect do
      described_class.new(40)
    end.not_to raise_error
  end

  it 'should be assigned 0 when required experience is empty' do
    experience = described_class.new('')
    expect(experience.years).to eq(0)
  end

  it 'should be equal to another JobOfferExperience with the same years' do
    another_experience = described_class.new(5)
    expect(experience).to eq(another_experience)
  end
end
