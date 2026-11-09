require 'integration_helper'
require_relative '../../dominio/chat'
require_relative '../../dominio/usuario'

describe 'RepositorioUsuarios', :integration do
  let(:chat) { Chat.new(123) }

  it 'se crea un usuario con chat y email' do
    juan = Usuario.new('juan@test.com', chat, 'Juan', 'Perez')

    expect(juan.email).to eq('juan@test.com')
    expect(juan.chat).to eq(chat)
  end

  it 'no deberia poder crearse sin chat' do
    expect { Usuario.new('juan@test.com', nil, 'Juan', 'Perez') }
      .to raise_error(UsuarioSinChatError)
  end

  it 'deberia crearse con nombre y apellido' do
    usuario = Usuario.new('juan@test.com', chat, 'Juan', 'Perez')

    expect(usuario.nombre).to eq('Juan')
    expect(usuario.apellido).to eq('Perez')
  end

  xit 'deberia fallar registro cuando el email no tiene arroba' do
    expect do
      Usuario.new('juan.perezgmail.com', chat, 'Juan', 'Perez')
    end.to raise_error('Formato de correo electrónico inválido')
  end
end
