require 'spec_helper'

describe JobOfferDetails do
  let(:owner) do
    user = User.register_with_strong_password('Alan', 'alan@turing.com', 'Securepwd5')
    user.id = 1
    user
  end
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
