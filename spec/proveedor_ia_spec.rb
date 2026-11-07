require 'spec_helper'
require "#{File.dirname(__FILE__)}/../dominio/proveedor_ia"

describe 'ProveedorIA' do
  let(:base_url) { 'https://urlficticia.com/v1beta' }

  xit 'deberia parsear datos de registro' do # rubocop:disable RSpec/ExampleLength,RSpec/PendingWithoutReason
    proveedor_ia = ProveedorIA.new(base_url)
    mensaje = 'Mi nombre completo es Juan Pérez, mi correo es juan.perez@example.com'

    datos = proveedor_ia.parsear_datos_registro(mensaje)

    expect(datos.nombre).to eq('Juan')
    expect(datos.apellido).to eq('Pérez')
    expect(datos.email).to eq('juan.perez@example.com')
  end
end
