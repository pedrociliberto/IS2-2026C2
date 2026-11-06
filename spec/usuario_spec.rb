require 'spec_helper'

require "#{File.dirname(__FILE__)}/../dominio/usuario"

describe 'Usuario' do
  it 'deberia crear un usuario con chat_id y estado' do
    usuario = Usuario.new(1, nil)
    expect(usuario.chat_id).to eq(1)
    expect(usuario.estado).to be_nil
  end
end
