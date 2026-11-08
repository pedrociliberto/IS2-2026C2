require 'integration_helper'
require_relative '../../dominio/chat'
require_relative '../../persistencia/repositorio_chats'

describe 'RepositorioChats', :integration do
  it 'deberia guardar un chat y recuperarlo por chat_id con su estado' do
    repositorio = RepositorioChats.new
    chat = Chat.new(123)
    chat.actualizar_estado('disponible')
    repositorio.save(chat)

    expect(repositorio.buscar_por_chat_id(123).estado).to eq('disponible')
  end
end
