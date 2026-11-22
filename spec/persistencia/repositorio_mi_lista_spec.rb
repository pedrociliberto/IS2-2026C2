require 'integration_helper'
require_relative '../../dominio/chat'
require_relative '../../dominio/usuario'
require_relative '../../dominio/mi_lista'
require_relative '../../dominio/contenido/pelicula'
require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/miniserie'
require_relative '../../dominio/contenido/episodio'
require_relative '../../persistencia/repositorio_chats'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_mi_lista'

describe 'RepositorioMiLista', :integration do
  let(:repositorio_usuarios) { RepositorioUsuarios.new(RepositorioChats.new) }
  let(:repositorio_contenidos) { RepositorioContenidos.new }
  let(:repositorio) { RepositorioMiLista.new(repositorio_usuarios, repositorio_contenidos) }
  let(:usuario) do
    repositorio_usuarios.save(Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez'))
  end
  let(:pelicula) do
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))
  end

  it 'deberia recuperar una lista vacia para un usuario sin contenidos' do
    mi_lista = repositorio.buscar_por_usuario(usuario)

    expect(mi_lista).to have_attributes(usuario:, contenidos: [])
  end

  it 'deberia guardar la lista de un usuario y recuperarla' do
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)
    repositorio.save(mi_lista)

    recuperada = repositorio.buscar_por_usuario(usuario)

    expect(recuperada.contenidos.map(&:identificador)).to eq(['PELI001'])
  end

  it 'no deberia duplicar contenidos al guardar la lista mas de una vez' do
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)
    repositorio.save(mi_lista)
    repositorio.save(mi_lista)

    recuperada = repositorio.buscar_por_usuario(usuario)

    expect(recuperada.contenidos.map(&:identificador)).to eq(['PELI001'])
  end

  it 'deberia borrar los contenidos eliminados al guardar la lista' do
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)
    repositorio.save(mi_lista)
    mi_lista.eliminar('Inception')
    repositorio.save(mi_lista)

    recuperada = repositorio.buscar_por_usuario(usuario)

    expect(recuperada.contenidos).to be_empty
  end

  it 'deberia borrar la lista de un usuario' do
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)
    repositorio.save(mi_lista)

    repositorio.borrar_por_usuario(usuario)

    expect(repositorio.all).to be_empty
  end
end
