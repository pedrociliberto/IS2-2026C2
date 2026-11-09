# rubocop:disable all
ENV['APP_MODE'] = 'test'
ENV['TEST_FEATURES'] = 'true'

require 'rack/test'
require 'rspec/expectations'
require_relative '../../app.rb'
require 'faraday'

DB = Configuration.db
Sequel.extension :migration
logger = Configuration.logger
db = Configuration.db
db.loggers << logger
Sequel::Migrator.run(db, 'db/migrations')

include Rack::Test::Methods
def app
  Sinatra::Application
end

Before do |_scenario|
  Faraday.post('/reset')
end

After do |_scenario|
  Faraday.post('/reset')
end