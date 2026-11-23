require 'spec_helper'
require "#{File.dirname(__FILE__)}/../../dominio/estados/estado_calificando"
require "#{File.dirname(__FILE__)}/../doubles/conector_api_mock"
require "#{File.dirname(__FILE__)}/../doubles/proveedor_ia_mock"

describe EstadoCalificando do
  let(:conector_api) { ConectorApiMock.new }
  let(:proveedor_ia) { ProveedorIAMock.new }
  let(:usuario) { Usuario.new(1, described_class.new) }
  let(:estado) { described_class.new }

  it 'reenvia la solicitud de calificacion' do
    expect(conector_api).to receive(:reenviar_solicitud_de_calificacion).with(usuario.chat_id)
    estado.procesar_mensaje(usuario, 'mensaje de calificacion', conector_api, proveedor_ia)
  end
end
