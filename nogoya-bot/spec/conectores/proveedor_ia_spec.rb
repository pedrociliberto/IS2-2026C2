require 'spec_helper'
require "#{File.dirname(__FILE__)}/../../conectores/proveedor_ia"

def stub_request_obtener_datos_registro_exito(base_url, modelo, api_key)
  respuesta_ia = {
    'es_intento_de_registro' => true,
    'nombre' => 'Juan',
    'apellido' => 'Pérez',
    'email' => 'juan.perez@example.com'
  }
  stub_request_gemini(base_url, modelo, api_key, respuesta_ia)
end

def stub_request_obtener_datos_registro_no_reconocidos(base_url, modelo, api_key)
  respuesta_ia = {
    'es_intento_de_registro' => false,
    'nombre' => nil,
    'apellido' => nil,
    'email' => nil
  }
  stub_request_gemini(base_url, modelo, api_key, respuesta_ia)
end

def stub_request_obtener_datos_registro_incompletos(base_url, modelo, api_key)
  respuesta_ia = {
    'es_intento_de_registro' => true,
    'nombre' => 'Juan',
    'apellido' => nil,
    'email' => nil
  }
  stub_request_gemini(base_url, modelo, api_key, respuesta_ia)
end

def stub_request_gemini(base_url, modelo, api_key, respuesta_ia)
  gemini_response_body = {
    'candidates' => [
      {
        'content' => {
          'parts' => [
            { 'text' => respuesta_ia.to_json }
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

  it 'deberia parsear datos de registro' do
    stub_request_obtener_datos_registro_exito(base_url, modelo, api_key)

    proveedor_ia = ProveedorIA.new(base_url)
    mensaje = 'Mi nombre completo es Juan Pérez, mi correo es juan.perez@example.com'

    datos = proveedor_ia.parsear_datos_registro(mensaje)

    expect(datos.nombre).to eq('Juan')
    expect(datos.apellido).to eq('Pérez')
    expect(datos.email).to eq('juan.perez@example.com')
  end

  it 'deberia lanzar error cuando el mensaje no es un intento de registro' do
    stub_request_obtener_datos_registro_no_reconocidos(base_url, modelo, api_key)

    proveedor_ia = ProveedorIA.new(base_url)
    mensaje = '¿Qué películas tienen?'

    expect { proveedor_ia.parsear_datos_registro(mensaje) }.to raise_error(DatosRegistroNoReconocidosError)
  end

  it 'deberia devolver datos incompletos cuando el mensaje es un intento de registro' do
    stub_request_obtener_datos_registro_incompletos(base_url, modelo, api_key)

    proveedor_ia = ProveedorIA.new(base_url)
    mensaje = 'Soy Juan'

    datos = proveedor_ia.parsear_datos_registro(mensaje)

    expect(datos.nombre).to eq('Juan')
    expect(datos.apellido).to be_nil
    expect(datos.email).to be_nil
  end

  it 'deberia interpretar intencion de consultar tipos de sugerencias' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_tipos_de_sugerencias' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('¿Qué tipos de sugerencias ofrecen?')

    expect(intencion).to eq(:procesar_mensaje_tipos_de_sugerencias)
  end

  it 'deberia interpretar un saludo como intencion de saludo' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_saludo' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('Buenas tardes, ¿cómo estás?')

    expect(intencion).to eq(:procesar_mensaje_saludo)
    expect(a_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .with { |request| request.body.include?('saludo') }).to have_been_made
  end

  it 'deberia interpretar intencion de sugerencia "Solo quiero distender"' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_sugerencia_solo_quiero_distender' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('Quiero distenderme')

    expect(intencion).to eq(:procesar_mensaje_sugerencia_solo_quiero_distender)
  end

  it 'deberia interpretar intencion de consultar novedades' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_novedades' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('¿Qué hay de nuevo?')

    expect(intencion).to eq(:procesar_mensaje_novedades)
  end

  it 'deberia interpretar intencion de sugerencia "Salir de mi zona de confort"' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_sugerencia_salir_de_confort' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('Quiero salir de mi zona de confort')

    expect(intencion).to eq(:procesar_mensaje_sugerencia_salir_de_confort)
  end

  it 'deberia interpretar intencion de sugerencia para juntarse con otro usuario' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_sugerencia_juntarse' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('Quiero que hoy elija @juan, porque tenemos un plan')

    expect(intencion).to eq(:procesar_mensaje_sugerencia_juntarse)
    expect(a_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .with { |request| request.body.include?('procesar_mensaje_sugerencia_juntarse') }).to have_been_made
  end

  it 'deberia interpretar intencion de agregar un contenido a Mi Lista' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_agregar_a_mi_lista' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('Quiero agregar El Padrino a mi lista')

    expect(intencion).to eq(:procesar_mensaje_agregar_a_mi_lista)
    expect(a_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .with { |request| request.body.include?('procesar_mensaje_agregar_a_mi_lista') }).to have_been_made
  end

  it 'deberia extraer el nombre del contenido a agregar a Mi Lista' do
    stub_request_gemini(base_url, modelo, api_key, { 'nombre_contenido' => 'El Padrino' })

    proveedor_ia = ProveedorIA.new(base_url)
    nombre_contenido = proveedor_ia.extraer_nombre_contenido('Quiero agregar El Padrino a mi lista')

    expect(nombre_contenido).to eq('El Padrino')
  end

  it 'deberia interpretar intencion de consultar Mi Lista' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_consultar_mi_lista' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('¿Qué tengo en mi lista?')

    expect(intencion).to eq(:procesar_mensaje_consultar_mi_lista)
    expect(a_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .with { |request| request.body.include?('procesar_mensaje_consultar_mi_lista') }).to have_been_made
  end

  it 'deberia interpretar intencion de eliminar un contenido de Mi Lista' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_eliminar_de_mi_lista' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('Ya vi Inception, sacala de mi lista')

    expect(intencion).to eq(:procesar_mensaje_eliminar_de_mi_lista)
    expect(a_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .with { |request| request.body.include?('procesar_mensaje_eliminar_de_mi_lista') }).to have_been_made
  end

  it 'deberia extraer el nombre del contenido a eliminar de Mi Lista' do
    stub_request_gemini(base_url, modelo, api_key, { 'nombre_contenido' => 'Inception' })

    proveedor_ia = ProveedorIA.new(base_url)
    nombre_contenido = proveedor_ia.extraer_nombre_contenido('Ya vi Inception, sacala de mi lista')

    expect(nombre_contenido).to eq('Inception')
    expect(a_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .with { |request| request.body.include?('eliminar') }).to have_been_made
  end

  it 'deberia interpretar un mensaje desconocido como no entendido' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_no_entendido' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('Me compré unas zapatillas nuevas')

    expect(intencion).to eq(:procesar_mensaje_no_entendido)
    expect(a_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .with { |request| request.body.include?('procesar_mensaje_no_entendido') }).to have_been_made
  end

  it 'deberia interpretar intencion de compartir un contenido con otro usuario' do
    stub_request_gemini(base_url, modelo, api_key, { 'intencion' => 'procesar_mensaje_compartir_contenido' })

    proveedor_ia = ProveedorIA.new(base_url)
    intencion = proveedor_ia.interpretar_intencion('Che, avisale a @ana que vea Inception')

    expect(intencion).to eq(:procesar_mensaje_compartir_contenido)
    expect(a_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .with { |request| request.body.include?('procesar_mensaje_compartir_contenido') }).to have_been_made
  end

  it 'deberia extraer el nombre del contenido a compartir con otro usuario' do
    stub_request_gemini(base_url, modelo, api_key, { 'nombre_contenido' => 'Inception' })

    proveedor_ia = ProveedorIA.new(base_url)
    nombre_contenido = proveedor_ia.extraer_nombre_contenido('Che, avisale a @ana que vea Inception')

    expect(nombre_contenido).to eq('Inception')
    expect(a_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .with { |request| request.body.include?('compartir') }).to have_been_made
  end

  it 'deberia fallar indicando que la IA no esta disponible cuando la API de IA responde con error' do
    stub_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .to_return(
        status: 503,
        body: { 'error' => { 'message' => 'This model is currently experiencing high demand.' } }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )

    proveedor_ia = ProveedorIA.new(base_url)
    allow(proveedor_ia.logger).to receive(:error)

    expect { proveedor_ia.interpretar_intencion('Hola') }.to raise_error(IaNoDisponibleError)
  end

  it 'deberia fallar indicando que la IA no esta disponible cuando no se puede conectar con la API de IA' do
    stub_request(:post, "#{base_url}/models/#{modelo}:generateContent").to_timeout

    proveedor_ia = ProveedorIA.new(base_url)
    allow(proveedor_ia.logger).to receive(:error)

    expect { proveedor_ia.interpretar_intencion('Hola') }.to raise_error(IaNoDisponibleError)
  end

  it 'deberia fallar indicando que la respuesta de la IA vino vacia cuando no trae texto generado' do
    stub_request(:post, "#{base_url}/models/#{modelo}:generateContent")
      .to_return(status: 200, body: { candidates: [] }.to_json, headers: { 'Content-Type' => 'application/json' })

    proveedor_ia = ProveedorIA.new(base_url)

    expect { proveedor_ia.interpretar_intencion('Hola') }.to raise_error(RespuestaIaVaciaError)
  end
end
