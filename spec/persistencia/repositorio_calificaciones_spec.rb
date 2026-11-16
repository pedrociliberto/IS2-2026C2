require 'integration_helper'
require_relative '../../dominio/chat'
require_relative '../../dominio/usuario'
require_relative '../../dominio/contenido/pelicula'
require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/miniserie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'
require_relative '../../dominio/calificacion'
require_relative '../../persistencia/repositorio_chats'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_episodios'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_calificaciones'

describe 'RepositorioCalificaciones', :integration do
  let(:repositorio_usuarios) { RepositorioUsuarios.new(RepositorioChats.new) }
  let(:repositorio_contenidos) { RepositorioContenidos.new(RepositorioEpisodios.new) }
  let(:repositorio) { RepositorioCalificaciones.new(repositorio_usuarios, repositorio_contenidos) }
  let(:usuario) do
    repositorio_usuarios.save(Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez'))
  end
  let(:pelicula) do
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))
  end

  it 'deberia guardar una calificación y recuperarla por usuario y contenido' do
    repositorio.save(Calificacion.new(usuario, pelicula, 4))

    calificacion = repositorio.buscar_por_usuario_y_contenido(usuario, 'PELI001')

    expect(calificacion.puntaje).to eq(4)
    expect(calificacion.usuario.email).to eq('juan@mail.com')
    expect(calificacion.contenido).to have_attributes(identificador: 'PELI001')
  end

  it 'deberia devolver nil si el usuario no calificó el contenido' do
    expect(repositorio.buscar_por_usuario_y_contenido(usuario, 'PELI001')).to be_nil
  end

  it 'deberia actualizar una calificación existente sin duplicarla' do
    repositorio.save(Calificacion.new(usuario, pelicula, 4))
    calificacion = repositorio.buscar_por_usuario_y_contenido(usuario, 'PELI001')
    calificacion.cambiar_puntaje(2)

    repositorio.save(calificacion)

    expect(repositorio.buscar_por_usuario(usuario).map(&:puntaje)).to eq([2])
  end

  it 'deberia devolver todas las calificaciones de un contenido' do
    usuario2 = repositorio_usuarios.save(Usuario.new('ana@mail.com', Chat.new(456), 'Ana',
                                                     'Garcia'))
    repositorio.save(Calificacion.new(usuario, pelicula, 4))
    repositorio.save(Calificacion.new(usuario2, pelicula, 5))

    calificaciones = repositorio.buscar_por_contenido(pelicula)

    expect(calificaciones.map(&:puntaje)).to match_array([4, 5])
  end
end
