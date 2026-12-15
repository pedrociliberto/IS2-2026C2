require 'integration_helper'
require_relative '../../dominio/chat'
require_relative '../../dominio/contenido/pelicula'
require_relative '../../dominio/mi_lista'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_chats'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_mi_lista'
require_relative '../../persistencia/repositorio_usuarios'

describe 'RepositorioUsuarios', :integration do
  let(:repositorio_chats) { RepositorioChats.new }
  let(:repositorio) { RepositorioUsuarios.new(repositorio_chats) }
  let(:chat) { repositorio_chats.save(Chat.new(123)) }

  it 'deberia guardar y asignar id si el usuario es nuevo' do
    juan = Usuario.new('juan@test.com', chat, 'Juan', 'Perez')
    repositorio.save(juan)
    expect(juan.id).not_to be_nil
  end

  it 'deberia recuperar todos' do
    cantidad_de_usuarios_iniciales = repositorio.all.size
    juan = Usuario.new('juan@test.com', chat, 'Juan', 'Perez')
    repositorio.save(juan)
    expect(repositorio.all.size).to be(cantidad_de_usuarios_iniciales + 1)
  end

  it 'deberia devolver un usuario por chat_id si ya esta registrado' do
    juan = Usuario.new('juan@test.com', chat, 'Juan', 'Perez')
    repositorio.save(juan)
    usuario_encontrado = repositorio.buscar_por_chat_id(123)
    expect(usuario_encontrado.id).to eq(juan.id)
    expect(usuario_encontrado.email).to eq('juan@test.com')
    expect(usuario_encontrado.chat.chat_id).to eq(123)
  end

  it 'deberia devolver nil si no existe un usuario con ese chat_id' do
    expect(repositorio.buscar_por_chat_id(999)).to be_nil
  end

  it 'deberia guardar y recuperar nombre y apellido del usuario' do
    repositorio.save(Usuario.new('test@test.com', chat, 'Franco', 'Etcheverry'))

    usuario = repositorio.buscar_por_chat_id(123)

    expect(usuario.nombre).to eq('Franco')
    expect(usuario.apellido).to eq('Etcheverry')
  end

  it 'deberia fallar al traer un usuario cuyo chat no existe' do
    DB[:usuarios].insert(email: 'juan@test.com', chat_id: 999)

    expect { repositorio.buscar_por_chat_id(999) }.to raise_error(UsuarioSinChatError)
  end

  it 'deberia guardar el chat asociado al guardar el usuario' do
    repositorio.save(Usuario.new('juan@test.com', Chat.new(456), 'Juan', 'Perez'))

    expect(repositorio_chats.buscar_por_chat_id(456)).not_to be_nil
    expect(repositorio.buscar_por_chat_id(456).chat.chat_id).to eq(456)
  end

  it 'deberia actualizar el estado del chat al guardar el usuario' do
    chat.actualizar_estado(:disponible)

    repositorio.save(Usuario.new('juan@test.com', chat, 'Juan', 'Perez'))

    expect(repositorio_chats.buscar_por_chat_id(123).estado).to eq(:disponible)
  end

  it 'deberia poder existir un chat sin usuario' do
    chat

    expect(repositorio.buscar_por_chat_id(123)).to be_nil
    expect(repositorio_chats.buscar_por_chat_id(123)).not_to be_nil
  end

  it 'deberia poder buscar un usuario por email' do
    repositorio.save(Usuario.new('juan@test.com', chat, 'Juan', 'Perez'))

    usuario = repositorio.buscar_por_email('juan@test.com')

    expect(usuario.email).to eq('juan@test.com')
  end
end
