# rubocop:disable all
ENV['APP_MODE'] = 'test'
ENV['TEST_FEATURES'] = 'true'

require 'rack/test'
require 'rspec/expectations'
require_relative '../../app.rb'
require_relative '../../spec/doubles/conector_catalogo_mock'
require_relative '../../spec/doubles/conector_telegram_mock'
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

def usar_conectores_mock
  settings = Sinatra::Application.settings
  conector_catalogo = ConectorCatalogoMock.new
  conector_telegram = ConectorTelegramMock.new
  conector_clima = ConectorClimaMock.new
  Sinatra::Application.set :conector_catalogo, conector_catalogo
  Sinatra::Application.set :conector_telegram, conector_telegram
  Sinatra::Application.set :conector_clima, conector_clima
  Sinatra::Application.set :sistema_catalogo, SistemaCatalogo.new(settings.repositorio_contenidos, conector_catalogo, settings.proveedor_fecha)
  Sinatra::Application.set :sistema_visualizaciones, SistemaVisualizaciones.new(settings.repositorio_usuarios, settings.repositorio_contenidos,
                                                                                settings.repositorio_visualizaciones, settings.repositorio_solicitudes_calificacion,
                                                                                conector_telegram)
  Sinatra::Application.set :sistema_calificaciones, SistemaCalificaciones.new(settings.repositorio_usuarios, settings.repositorio_contenidos, settings.repositorio_solicitudes_calificacion,
                                                                              settings.repositorio_calificaciones, conector_telegram)
  Sinatra::Application.set :sistema_fiuflix, SistemaFiuFlix.new(
                                                                RepositoriosUsuario.new(settings.repositorio_usuarios, settings.repositorio_chats, settings.repositorio_mi_lista),
                                                                RepositoriosContenido.new(settings.repositorio_contenidos,
                                                                                          settings.repositorio_visualizaciones,
                                                                                          settings.repositorio_solicitudes_calificacion,
                                                                                          settings.repositorio_calificaciones),
                                                                ConectoresFiuflix.new(conector_catalogo, conector_telegram, conector_clima,
                                                                                      settings.proveedor_fecha)
                                                              )
end

Before do |_scenario|
  usar_conectores_mock
  Faraday.post('/reset')
end

After do |_scenario|
  Faraday.post('/reset')
end