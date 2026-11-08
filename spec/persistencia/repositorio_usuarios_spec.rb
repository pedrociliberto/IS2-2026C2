require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_usuarios'

describe 'RepositorioUsuarios', :integration do
  it 'deberia guardar y asignar id si el usuario es nuevo' do
    juan = Usuario.new('juan@test.com', 1)
    RepositorioUsuarios.new.save(juan)
    expect(juan.id).not_to be_nil
  end

  it 'deberia recuperar todos' do
    repositorio = RepositorioUsuarios.new
    cantidad_de_usuarios_iniciales = repositorio.all.size
    juan = Usuario.new('juan@test.com', 1)
    repositorio.save(juan)
    expect(repositorio.all.size).to be(cantidad_de_usuarios_iniciales + 1)
  end

  it 'deberia devolver un usuario por chat_id si ya esta registrado' do
    repositorio = RepositorioUsuarios.new
    juan = Usuario.new('juan@test.com', 123)
    repositorio.save(juan)
    usuario_encontrado = repositorio.buscar_por_chat_id(123)
    expect(usuario_encontrado.id).to eq(juan.id)
    expect(usuario_encontrado.email).to eq('juan@test.com')
    expect(usuario_encontrado.chat_id).to eq(123)
  end

  it 'deberia devolver nil si no existe un usuario con ese chat_id' do
    expect(RepositorioUsuarios.new.buscar_por_chat_id(999)).to be_nil
  end

  it 'deberia guardar y recuperar nombre y apellido del usuario' do
    repositorio = RepositorioUsuarios.new
    repositorio.save(Usuario.new('test@test.com', 123, 'Franco', 'Etcheverry'))

    usuario = repositorio.buscar_por_chat_id(123)

    expect(usuario.nombre).to eq('Franco')
    expect(usuario.apellido).to eq('Etcheverry')
  end
end
