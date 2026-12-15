require 'spec_helper'
require "#{File.dirname(__FILE__)}/../dominio/usuario"
require "#{File.dirname(__FILE__)}/../dominio/estados/estado_disponible"
require "#{File.dirname(__FILE__)}/../dominio/estados/estado_registrando"
require_relative './doubles/conector_api_mock'
require_relative './doubles/proveedor_ia_mock'

describe 'Usuario' do
  it 'deberia crear un usuario con chat_id y estado' do
    usuario = Usuario.new(1, EstadoRegistrando.new)
    expect(usuario.chat_id).to eq(1)
    expect(usuario.estado).to be_a(EstadoRegistrando)
  end

  it 'deberia actualizar su estado al indicado' do
    usuario = Usuario.new(1, EstadoRegistrando.new)
    usuario.actualizar_estado(EstadoDisponible.new)
    expect(usuario.estado).to be_a(EstadoDisponible)
  end

  it 'deberia crear un usuario con su user handle' do
    usuario = Usuario.new(1, EstadoDisponible.new, 'ana')
    expect(usuario.user_handle).to eq('ana')
  end

  it 'deberia procesar un mensaje segun su estado' do
    estado_mock = instance_double(EstadoDisponible)
    conector_api = ConectorApiMock.new
    proveedor_ia = ProveedorIAMock.new
    usuario = Usuario.new(1, estado_mock)
    expect(estado_mock).to receive(:procesar_mensaje).with(usuario, 'Hola', conector_api, proveedor_ia)

    usuario.procesar_mensaje_segun_estado('Hola', conector_api, proveedor_ia)
  end
end
