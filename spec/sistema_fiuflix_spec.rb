require 'spec_helper'

require "#{File.dirname(__FILE__)}/../dominio/sistema_fiuflix"

describe 'SistemaFiuFlix' do
  let(:conector_api) { instance_double(ConectorApi, obtener_usuario_con_chat_id: nil) }
  let(:sistema_fiuflix) do
    SistemaFiuFlix.new(conector_api)
  end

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
end
