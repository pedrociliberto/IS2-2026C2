require 'integration_helper'
require_relative '../../dominio/usuario'

describe 'RepositorioUsuarios', :integration do
  it 'se crea un usuario con chat_id y email' do
    juan = Usuario.new('juan@test.com', 123)

    expect(juan.email).to eq('juan@test.com')
    expect(juan.chat_id).to eq(123)
  end

  it 'deberia crearse con nombre y apellido' do
    usuario = Usuario.new('juan@test.com', 123, 'Juan', 'Perez')

    expect(usuario.nombre).to eq('Juan')
    expect(usuario.apellido).to eq('Perez')
  end
end
