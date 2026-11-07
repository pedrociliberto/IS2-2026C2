require 'spec_helper'

require "#{File.dirname(__FILE__)}/../dominio/sistema_fiuflix"
require "#{File.dirname(__FILE__)}/doubles/conector_api_mock"
require "#{File.dirname(__FILE__)}/doubles/proveedor_ia_mock"

describe 'SistemaFiuFlix' do
  let(:sistema_fiuflix) { SistemaFiuFlix.new(ConectorApiMock.new, ProveedorIaMock.new) }

  it 'deberia obtener mensaje de saludo y responder con mensaje de registro cuando el usuario no esta registrado' do # rubocop:disable RSpec/ExampleLength
    mensaje = 'Hola, buenas tardes'
    respuesta_esperada = <<~TEXT
      ¡Bienvenido a FiuFlix! 🎬🍿
      Para continuar, tenés que registrarte en la plataforma. Ingresá los siguientes datos:
      - Correo electrónico
      - Nombre
      - Apellido
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje)).to eq(respuesta_esperada)
  end

  it 'deberia obtener datos de registro validos y responder con mensaje de confirmacion luego de la bienvenida' do
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes')
    mensaje = 'usuario@ejemplo.com Juan Pérez'
    respuesta_esperada = '¡Has sido registrado exitosamente! 😃'
    expect(sistema_fiuflix.manejar_mensaje(1, mensaje)).to eq(respuesta_esperada)
  end
end
