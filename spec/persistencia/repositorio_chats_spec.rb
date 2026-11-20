require 'integration_helper'
require_relative '../../dominio/chat'
require_relative '../../persistencia/repositorio_chats'

describe 'RepositorioChats', :integration do
  it 'deberia guardar un chat y recuperarlo por chat_id con su estado' do
    repositorio = RepositorioChats.new
    chat = Chat.new(123)
    chat.actualizar_estado(:disponible)
    repositorio.save(chat)

    expect(repositorio.buscar_por_chat_id(123).estado).to eq(:disponible)
  end

  it 'deberia devolver nil si no existe un chat con ese chat_id' do
    expect(RepositorioChats.new.buscar_por_chat_id(999)).to be_nil
  end

  it 'deberia guardar un chat con su user_handle y recuperarlo por chat_id' do
    repositorio = RepositorioChats.new
    chat = Chat.new(123, '@juan')
    repositorio.save(chat)

    expect(repositorio.buscar_por_chat_id(123).user_handle).to eq('juan')
  end

  it 'deberia poder buscar un chat por su user_handle' do
    repositorio = RepositorioChats.new
    chat = Chat.new(123, '@maria')
    repositorio.save(chat)

    expect(repositorio.buscar_por_user_handle('maria').chat_id).to eq(123)
  end
end
