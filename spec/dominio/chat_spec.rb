require_relative '../../dominio/chat'

describe 'Chat' do
  it 'deberia crearse con su chat_id en estado registrando' do
    chat = Chat.new(123)

    expect(chat.chat_id).to eq(123)
    expect(chat.estado).to eq('registrando')
  end

  it 'deberia poder actualizar su estado' do
    chat = Chat.new(123)
    chat.actualizar_estado('disponible')
    expect(chat.estado).to eq('disponible')
  end
end
