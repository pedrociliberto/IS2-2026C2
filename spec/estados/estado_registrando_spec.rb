require 'spec_helper'
require "#{File.dirname(__FILE__)}/../../dominio/estados/estado_registrando"
require "#{File.dirname(__FILE__)}/../doubles/conector_api_mock"
require "#{File.dirname(__FILE__)}/../doubles/proveedor_ia_mock"

describe EstadoRegistrando do
  let(:conector_api) { ConectorApiMock.new }
  let(:proveedor_ia) { ProveedorIAMock.new }
  let(:usuario) { Usuario.new(1, described_class.new) }
  let(:estado) { described_class.new }

  it 'registra al usuario con datos validos y lo pasa a EstadoDisponible' do
    respuesta = estado.procesar(usuario, 'usuario@ejemplo.com Juan Pérez', conector_api, proveedor_ia)

    expect(respuesta.generar).to eq('¡Has sido registrado exitosamente! 😃')
    expect(usuario.estado).to eq(:disponible)
  end
end
