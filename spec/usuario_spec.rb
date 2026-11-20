require 'spec_helper'

require "#{File.dirname(__FILE__)}/../dominio/usuario"

describe 'Usuario' do
  it 'deberia crear un usuario con chat_id y estado' do
    usuario = Usuario.new(1, :registrando)
    expect(usuario.chat_id).to eq(1)
    expect(usuario.estado).to eq(:registrando)
  end

  it 'deberia actualizar su estado al indicado' do
    usuario = Usuario.new(1, :registrando)
    usuario.actualizar_estado(:disponible)
    expect(usuario.estado).to eq(:disponible)
  end

  it 'deberia crear un usuario con su user handle' do
    usuario = Usuario.new(1, :disponible, 'ana')
    expect(usuario.user_handle).to eq('ana')
  end
end
