require 'spec_helper'
require "#{File.dirname(__FILE__)}/../../dominio/estados/estado_registrando"
require "#{File.dirname(__FILE__)}/../../dominio/estados/estado_disponible"
require "#{File.dirname(__FILE__)}/../doubles/conector_api_mock"
require "#{File.dirname(__FILE__)}/../doubles/proveedor_ia_mock"

describe EstadoRegistrando do
  let(:conector_api) { ConectorApiMock.new }
  let(:proveedor_ia) { ProveedorIAMock.new }
  let(:usuario) { Usuario.new(1, described_class.new) }
  let(:estado) { described_class.new }

  it 'registra al usuario con datos validos y lo pasa a EstadoDisponible' do
    respuesta = estado.procesar_mensaje(usuario, 'usuario@ejemplo.com Juan Pérez', conector_api, proveedor_ia)

    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_confirmacion_registro.generar)
    expect(usuario.estado).to be_a(EstadoDisponible)
  end

  it 'devuelve error si falla parsear_datos_registro' do
    respuesta = estado.procesar_mensaje(usuario, '¿Qué películas tienen?', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_error_registro_datos_no_reconocidos.generar)
    expect(usuario.estado).to be_a(described_class)
  end
end
