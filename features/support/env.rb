# rubocop:disable all
ENV['APP_MODE'] = 'test'
ENV['TEST_FEATURES'] = 'true'

require 'rack/test'
require 'rspec/expectations'
require_relative '../../app.rb'
require_relative '../../spec/doubles/conector_catalogo_mock'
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

def usar_conector_catalogo_mock
  settings = Sinatra::Application.settings
  conector = ConectorCatalogoMock.new
  Sinatra::Application.set :conector_catalogo, conector
  Sinatra::Application.set :sistema_fiuflix, SistemaFiuFlix.new(settings.repositorio_usuarios,
                                                                settings.repositorio_chats,
                                                                settings.repositorio_contenidos,
                                                                conector,
                                                                settings.repositorio_visualizaciones)
end

Before do |_scenario|
  usar_conector_catalogo_mock
  Faraday.post('/reset')
end

After do |_scenario|
  Faraday.post('/reset')
end