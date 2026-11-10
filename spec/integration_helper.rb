# rubocop:disable all
require 'spec_helper'
require_relative '../config/configuration'
require_relative '../persistencia/repositorio_usuarios'
require_relative '../persistencia/repositorio_chats'
require_relative '../persistencia/repositorio_contenidos'
require_relative '../persistencia/repositorio_episodios'

ENV['APP_MODE'] = 'test'
RSpec.configure do |config|
  config.before :suite do
    DB = Configuration.db
    Sequel.extension :migration
    logger = Configuration.logger
    db = Configuration.db
    db.loggers << logger
    Sequel::Migrator.run(db, 'db/migrations')
  end

  config.after :each do
    RepositorioUsuarios.new(RepositorioChats.new).delete_all
    RepositorioChats.new.delete_all
    RepositorioContenidos.new(RepositorioEpisodios.new).delete_all
  end
end
