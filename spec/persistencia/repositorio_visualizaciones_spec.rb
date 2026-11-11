require 'integration_helper'
require_relative '../../dominio/chat'
require_relative '../../dominio/usuario'
require_relative '../../dominio/contenido/pelicula'
require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/miniserie'
require_relative '../../dominio/visualizacion'
require_relative '../../persistencia/repositorio_chats'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_episodios'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_visualizaciones'

describe 'RepositorioVisualizaciones', :integration do
  let(:repositorio_usuarios) { RepositorioUsuarios.new(RepositorioChats.new) }
  let(:repositorio_contenidos) { RepositorioContenidos.new(RepositorioEpisodios.new) }
  let(:repositorio) { RepositorioVisualizaciones.new(repositorio_usuarios, repositorio_contenidos) }
  let(:usuario) do
    repositorio_usuarios.save(Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez'))
  end
  let(:pelicula) do
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010))
  end

  it 'deberia guardar una visualización y recuperarla entre las de su usuario' do
    repositorio.save(Visualizacion.new(usuario, pelicula))

    visualizaciones = repositorio.buscar_por_usuario(usuario)

    expect(visualizaciones.size).to eq(1)
    expect(visualizaciones.first.usuario.email).to eq('juan@mail.com')
    expect(visualizaciones.first.contenido).to have_attributes(identificador: 'PELI001')
  end
end
