require 'integration_helper'
require_relative '../../dominio/chat'
require_relative '../../dominio/usuario'
require_relative '../../dominio/contenido/pelicula'
require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/miniserie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'
require_relative '../../dominio/solicitud_calificacion'
require_relative '../../persistencia/repositorio_chats'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_episodios'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_solicitudes_calificacion'

describe 'RepositorioSolicitudesCalificacion', :integration do
  let(:repositorio_usuarios) { RepositorioUsuarios.new(RepositorioChats.new) }
  let(:repositorio_contenidos) { RepositorioContenidos.new(RepositorioEpisodios.new) }
  let(:repositorio) do
    RepositorioSolicitudesCalificacion.new(repositorio_usuarios, repositorio_contenidos)
  end
  let(:usuario) do
    repositorio_usuarios.save(Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez'))
  end
  let(:pelicula) do
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010))
  end
  let(:otra_pelicula) do
    repositorio_contenidos.save(Pelicula.new('PELI002', 'Interstellar', 'Ciencia ficción', 2014))
  end

  it 'deberia guardar las solicitudes de un usuario y recuperarlas en el orden en que se crearon' do
    repositorio.save(SolicitudCalificacion.new(usuario, pelicula))
    repositorio.save(SolicitudCalificacion.new(usuario, otra_pelicula))

    solicitudes = repositorio.recuperar_por_usuario_en_orden_de_creacion(usuario)

    expect(solicitudes.map { |solicitud| solicitud.contenido.identificador })
      .to eq(%w[PELI001 PELI002])
    expect(solicitudes.first.usuario.email).to eq('juan@mail.com')
  end

  it 'deberia devolver una lista vacía si el usuario no tiene solicitudes' do
    expect(repositorio.recuperar_por_usuario_en_orden_de_creacion(usuario)).to eq([])
  end

  it 'deberia devolver una lista vacía si no hay usuario' do
    expect(repositorio.recuperar_por_usuario_en_orden_de_creacion(nil)).to eq([])
  end

  it 'deberia recuperar la solicitud de un usuario para un contenido y poder eliminarla' do
    repositorio.save(SolicitudCalificacion.new(usuario, pelicula))
    repositorio.save(SolicitudCalificacion.new(usuario, otra_pelicula))

    solicitud = repositorio.buscar_por_usuario_y_contenido(usuario, 'PELI001')
    expect(solicitud.contenido.identificador).to eq('PELI001')

    repositorio.destroy(solicitud)

    solicitudes = repositorio.recuperar_por_usuario_en_orden_de_creacion(usuario)
    expect(solicitudes.map { |pendiente| pendiente.contenido.identificador }).to eq(%w[PELI002])
  end

  it 'deberia devolver nil si el usuario no tiene solicitud para el contenido' do
    expect(repositorio.buscar_por_usuario_y_contenido(usuario, 'PELI001')).to be_nil
  end
end
