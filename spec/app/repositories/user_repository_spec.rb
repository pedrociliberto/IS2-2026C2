require 'integration_spec_helper'

describe UserRepository, :integration do
  let(:repository) { described_class.new }

  it 'should find by email' do
    joe_user = User.register_with_strong_password('Joe', 'joe@doe.com', 'Securepwd5')
    repository.save(joe_user)

    found_user = repository.find_by_email(joe_user.email)

    expect(found_user.email).to eq joe_user.email
    expect(found_user.id).to eq joe_user.id
  end

  it 'should retrieve all users' do
    initial_user_count = repository.all.size
    some_user = User.register_with_strong_password('Joe', 'joe@doe.com', 'Large_secure_pwd1')
    repository.save(some_user)

    users = repository.all

    expect(users.size).to eq(initial_user_count + 1)
  end
end
