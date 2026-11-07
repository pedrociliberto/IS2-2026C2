require 'spec_helper'

require "#{File.dirname(__FILE__)}/../dominio/datos_registro"

describe 'DatosRegistro' do
  it 'deberia crear una instancia con nombre, apellido y email' do
    datos_registro = DatosRegistro.new('Juan', 'Pérez', 'juan.perez@example.com')
    expect(datos_registro.nombre).to eq('Juan')
    expect(datos_registro.apellido).to eq('Pérez')
    expect(datos_registro.email).to eq('juan.perez@example.com')
  end
end
