require 'spec_helper'

describe JobOfferDetails do
  let(:owner) { User.new(id: 1, name: 'Alan', email: 'alan@turing.com', password: 'Securepwd5') }
  let(:details) { described_class.new(owner, 'Web Programmers', 'New York', 'WP New Work', 5) }

  describe 'attributes' do
    it 'returns the user and owner' do
      expect(details.user).to eq(owner)
      expect(details.owner).to eq(owner)
    end

    it 'returns the user id' do
      expect(details.user_id).to eq(1)
    end

    it 'returns the title, location, and description' do
      expect(details.title).to eq('Web Programmers')
      expect(details.location).to eq('New York')
      expect(details.description).to eq('WP New Work')
    end

    it 'returns the experience and required experience' do
      expect(details.experience).to eq(JobOfferExperience.new(5))
      expect(details.required_experience).to eq(5)
    end
  end

  describe '==' do
    it 'is equal to another instance with same fields' do
      another = described_class.new(owner, 'Web Programmers', 'New York', 'WP New Work', 5)
      expect(details).to eq(another)
    end

    it 'is not equal to another instance with different fields' do
      another = described_class.new(owner, 'Other Title', 'New York', 'WP New Work', 5)
      expect(details).not_to eq(another)
    end
  end
end
