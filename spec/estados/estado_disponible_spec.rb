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
    respuesta = estado.procesar_mensaje(usuario, '¿Qué tipos de sugerencias ofrecen?', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_tipos_de_sugerencias.generar)
  end

  it 'despacha la intencion de consultar sugerencia solo quiero distender' do
    respuesta = estado.procesar_mensaje(usuario, 'Quiero distenderme', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_sugerencia_solo_quiero_distender(['El Padrino', 'La Vida es Bella', 'El Pianista']).generar)
  end

  it 'despacha la intencion de consultar sugerencia salir de zona de confort' do
    respuesta = estado.procesar_mensaje(usuario, 'Quiero salir de mi zona de confort', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_sugerencia_salir_de_confort(['El Padrino', 'La Vida es Bella', 'El Pianista']).generar)
  end

  it 'despacha la intencion de consultar sugerencia juntarse con otro usuario' do
    respuesta = estado.procesar_mensaje(usuario, 'Sugerime lo que quiera @nuevo...', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_sugerencia_juntarse_sin_peliculas_vistas('El Señor de los Anillos').generar)
  end

  it 'despacha la intencion de agregar a mi lista' do
    respuesta = estado.procesar_mensaje(usuario, 'Quiero agregar El Padrino a mi lista', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_contenido_agregado_a_mi_lista('El Padrino').generar)
  end

  it 'despacha la intencion de consultar mi lista' do
    respuesta = estado.procesar_mensaje(usuario, '¿Qué tengo en mi lista?', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_mi_lista_vacia.generar)
  end

  it 'despacha la intencion de eliminar de mi lista' do
    respuesta = estado.procesar_mensaje(usuario, 'Quiero eliminar El Padrino de mi lista', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_contenido_no_esta_en_mi_lista.generar)
  end

  it 'despacha la intencion de consultar novedades' do
    respuesta = estado.procesar_mensaje(usuario, 'Quiero ver las novedades', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajesConOpciones.generar_mensaje_pregunta_tipo_novedades({ 'novedades:peliculas' => 'películas', 'novedades:series' => 'series',
                                                                                                           'novedades:miniseries' => 'miniseries' }).generar)
  end

  it 'despacha la intencion de mensaje no entendido' do
    respuesta = estado.procesar_mensaje(usuario, 'Mensaje no reconocido', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_no_entendido.generar)
  end

  it 'despacha la intencion de saludo' do
    conector_api.registrar_datos_usuario(usuario, DatosRegistro.new('Juan', 'Pérez', 'usuario@ejemplo.com'))
    respuesta = estado.procesar_mensaje(usuario, 'Hola', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajesMarkdown.generar_mensaje_saludo('Juan').generar)
  end

  it 'despacha la intencion de compartir contenido y devuelve confirmacion' do
    conector_api.guardar_usuario(Usuario.new(2, described_class.new, 'messi'))
    respuesta = estado.procesar_mensaje(usuario, 'Che, avisale a @messi que vea Inception', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_contenido_compartido('messi', 'Inception').generar)
  end

  it 'despacha la intencion de compartir contenido cuando no se ingresa el otro usuario' do
    respuesta = estado.procesar_mensaje(usuario, 'Quiero compartir Inception a un amigo', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_compartir_sin_otro_usuario.generar)
  end

  it 'despacha la intencion de compartir contenido cuando el usuario destino no esta registrado' do
    respuesta = estado.procesar_mensaje(usuario, 'Che, avisale a @NoRegistrado que vea Inception', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_compartir_usuario_no_registrado.generar)
  end

  it 'despacha la intencion de compartir contenido cuando el contenido no existe' do
    conector_api.guardar_usuario(Usuario.new(2, described_class.new, 'messi'))
    respuesta = estado.procesar_mensaje(usuario, 'Che, avisale a @messi que vea Contenido no existente', conector_api, proveedor_ia)
    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_contenido_no_disponible_para_compartir.generar)
  end
end
