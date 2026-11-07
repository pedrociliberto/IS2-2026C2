require 'spec_helper'
require "#{File.dirname(__FILE__)}/../dominio/proveedor_ia"

def stub_request_obtener_datos_registro_exito(base_url, modelo, api_key)
  json_respuesta_ia = {
    'nombre' => 'Juan',
    'apellido' => 'Pérez',
    'email' => 'juan.perez@example.com'
  }.to_json

  gemini_response_body = {
    'candidates' => [
      {
        'content' => {
          'parts' => [
            { 'text' => json_respuesta_ia }
          ]
        }
      }
    ]
  }

  stub_request(:post, "#{base_url}/models/#{modelo}:generateContent")
    .with(
      headers: {
        'Content-Type' => 'application/json',
        'X-Goog-Api-Key' => api_key
      }
    )
    .to_return(
      status: 200,
      body: gemini_response_body.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
end

describe 'ProveedorIA' do
  let(:modelo) { 'gemini-1.5-flash' }
  let(:api_key) { 'fake_gemini_api_key' }
  let(:base_url) { 'https://urlficticia.com/v1beta' }

  before(:each) do
    stub_const('ProveedorIA::MODELO_IA', modelo)
    stub_const('ProveedorIA::API_KEY_IA', api_key)
  end

  it 'deberia parsear datos de registro' do # rubocop:disable RSpec/ExampleLength
    stub_request_obtener_datos_registro_exito(base_url, modelo, api_key)

    proveedor_ia = ProveedorIA.new(base_url)
    mensaje = 'Mi nombre completo es Juan Pérez, mi correo es juan.perez@example.com'

    datos = proveedor_ia.parsear_datos_registro(mensaje)

    expect(datos.nombre).to eq('Juan')
    expect(datos.apellido).to eq('Pérez')
    expect(datos.email).to eq('juan.perez@example.com')
  end
end
