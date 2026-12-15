require 'spec_helper'

describe 'HealthController' do
  it 'should include version' do
    get '/health/version'
    expect(last_response.body.include?(Version.current)).to eq(true)
  end
end
