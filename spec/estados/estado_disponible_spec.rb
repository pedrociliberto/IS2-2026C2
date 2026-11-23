require 'spec_helper'
require "#{File.dirname(__FILE__)}/../../dominio/estados/estado_disponible"
require "#{File.dirname(__FILE__)}/../doubles/conector_api_mock"
require "#{File.dirname(__FILE__)}/../doubles/proveedor_ia_mock"

describe EstadoDisponible do
  let(:conector_api) { ConectorApiMock.new }
  let(:proveedor_ia) { ProveedorIAMock.new }
  let(:usuario) { Usuario.new(1, described_class.new) }
  let(:estado) { described_class.new }

  it 'despacha la intencion de consultar tipos de sugerencias' do
    respuesta = estado.procesar(usuario, '¿Qué tipos de sugerencias ofrecen?', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_tipos_de_sugerencias.generar)
  end
end
