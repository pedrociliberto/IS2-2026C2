require 'spec_helper'

require "#{File.dirname(__FILE__)}/../dominio/sistema_fiuflix"
require "#{File.dirname(__FILE__)}/doubles/conector_api_mock"
require "#{File.dirname(__FILE__)}/doubles/proveedor_ia_mock"
require_relative '../dominio/errores/errores_sistema_fiuflix'

describe 'SistemaFiuFlix' do
  let(:sistema_fiuflix) { SistemaFiuFlix.new(ConectorApiMock.new, ProveedorIAMock.new) }

  def procesar_registro
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes')
    sistema_fiuflix.manejar_mensaje(1, 'usuario@ejemplo.com Juan Pérez')
  end

  it 'deberia obtener mensaje de saludo y responder con mensaje de registro cuando el usuario no esta registrado' do
    mensaje = 'Hola, buenas tardes'
    respuesta_esperada = <<~TEXT
      ¡Bienvenido a FiuFlix! 🎬🍿
      Para continuar, tenés que registrarte en la plataforma. Ingresá los siguientes datos:
      - Correo electrónico
      - Nombre
      - Apellido
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia guardar al usuario con su user handle cuando envia su primer mensaje' do
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes', 'ana')

    conector_api = sistema_fiuflix.instance_variable_get(:@conector_api)
    expect(conector_api.recuperar_usuario_con_chat_id(1).user_handle).to eq('ana')
  end

  it 'no deberia guardar al usuario registrado cuando su user handle coincide con el guardado' do
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes', 'ana')
    sistema_fiuflix.manejar_mensaje(1, 'usuario@ejemplo.com Juan Pérez', 'ana')
    conector_api = sistema_fiuflix.instance_variable_get(:@conector_api)
    cantidad_de_guardados = conector_api.usuarios_guardados.size

    sistema_fiuflix.manejar_mensaje(1, 'Hola', 'ana')

    expect(conector_api.usuarios_guardados.size).to eq(cantidad_de_guardados)
  end

  it 'deberia actualizar el user handle de un usuario registrado cuando difiere del guardado' do
    procesar_registro
    sistema_fiuflix.manejar_mensaje(1, 'Hola', 'ana')

    conector_api = sistema_fiuflix.instance_variable_get(:@conector_api)
    expect(conector_api.recuperar_usuario_con_chat_id(1).user_handle).to eq('ana')
  end

  it 'deberia obtener datos de registro validos y responder con mensaje de confirmacion luego de la bienvenida' do
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes')
    mensaje = 'usuario@ejemplo.com Juan Pérez'
    respuesta_esperada = '¡Has sido registrado exitosamente! 😃'
    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder con error cuando el email tiene formato inválido luego de la bienvenida' do
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes')
    mensaje = 'correo_invalido Juan Pérez'
    respuesta_esperada = 'El correo electrónico ingresado es inválido 😔, ¡Ingresá los datos correctamente para poder finalizar el registro!'
    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder con error cuando el nombre o apellido no se ingresan luego de la bienvenida' do
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes')
    mensaje = 'usuario@ejemplo.com  Pérez'
    respuesta_esperada = 'Tanto el nombre como el apellido deben ser cadenas de texto 😁, ¡Ingresá los datos correctamente para poder finalizar el registro!'
    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder con error cuando el nombre o apellido contienen numeros luego de la bienvenida' do
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes')
    mensaje = 'usuario@ejemplo.com Juan1 Pérez'
    respuesta_esperada = 'Ni el nombre ni el apellido pueden contener números 😔, ¡Ingresá los datos correctamente para poder finalizar el registro!'
    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder con error cuando el email ya esta registrado luego de la bienvenida' do
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes')
    sistema_fiuflix.manejar_mensaje(1, 'usuario@ejemplo.com Juan Pérez')
    sistema_fiuflix.manejar_mensaje(2, 'Hola, buenas tardes')
    mensaje = 'usuario@ejemplo.com Juan Pérez'
    respuesta_esperada = 'El correo electrónico ingresado ya fue utilizado 😳, ¡Ingresá los datos correctamente para poder finalizar el registro!'
    expect(sistema_fiuflix.manejar_mensaje(2, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia pedir que se registre cuando el mensaje no es de registro luego de la bienvenida' do
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes')
    mensaje = '¿Qué películas tienen?'
    respuesta_esperada = <<~TEXT
      ¡Para empezar a disfrutar de FiuFlix primero tenés que registrarte! 🎬🍿
      Ingresá tu correo electrónico, nombre y apellido.
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT
    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia permitir registrarse luego de un mensaje que no es de registro' do
    sistema_fiuflix.manejar_mensaje(1, 'Hola, buenas tardes')
    sistema_fiuflix.manejar_mensaje(1, '¿Qué películas tienen?')
    mensaje = 'usuario@ejemplo.com Juan Pérez'
    respuesta_esperada = '¡Has sido registrado exitosamente! 😃'
    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder con un mensaje generico cuando la api devuelve un error inesperado durante el registro' do
    conector_api = ConectorApiMock.new
    allow(conector_api).to receive(:registrar_datos_usuario).and_raise(ErrorInesperadoApiError)
    sistema = SistemaFiuFlix.new(conector_api, ProveedorIAMock.new)

    sistema.manejar_mensaje(1, 'Hola, buenas tardes')
    respuesta_esperada = '¡Ups! Algo salió mal 😓, por favor intentá nuevamente.'
    expect(sistema.manejar_mensaje(1, 'usuario@ejemplo.com Juan Pérez').generar).to eq(respuesta_esperada)
  end

  it 'deberia pedir reenviar la solicitud de calificacion pendiente cuando el usuario esta calificando' do
    procesar_registro
    conector_api = sistema_fiuflix.instance_variable_get(:@conector_api)
    conector_api.recuperar_usuario_con_chat_id(1).actualizar_estado(EstadoCalificando.new)

    respuesta = sistema_fiuflix.manejar_mensaje(1, 'Hola, ¿cómo estás?')

    expect(conector_api.reenvios_de_solicitud).to eq([1])
    expect(respuesta).to be_nil
  end

  it 'deberia procesar la calificacion de un contenido y devolver el mensaje de confirmacion' do
    procesar_registro

    respuesta = sistema_fiuflix.procesar_calificacion(1, 'calificar:PELI001:5')

    esperado = GeneradorMensajes.generar_mensaje_confirmacion_calificacion(5)
    expect(respuesta.generar).to eq(esperado.generar)
    expect(sistema_fiuflix.instance_variable_get(:@conector_api).calificaciones)
      .to include({ email: 'usuario@ejemplo.com', id_contenido: 'PELI001', puntaje: 5 })
  end

  it 'deberia responder con error inesperado si la api esta desconectada al calificar' do
    conector = ConectorApiMock.new
    allow(conector).to receive(:recuperar_datos_usuario).and_raise(ApiDesconectadaError)
    sistema = SistemaFiuFlix.new(conector, ProveedorIAMock.new)

    respuesta = sistema.procesar_calificacion(1, 'calificar:PELI001:4')

    expect(respuesta.generar).to eq('¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')
  end

  it 'deberia responder con error inesperado si la api devuelve un error desconocido al calificar' do
    conector = ConectorApiMock.new
    allow(conector).to receive(:recuperar_datos_usuario).and_raise(ErrorInesperadoApiError)
    sistema = SistemaFiuFlix.new(conector, ProveedorIAMock.new)

    respuesta = sistema.procesar_calificacion(1, 'calificar:PELI001:4')

    expect(respuesta.generar).to eq('¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')
  end

  it 'deberia responder con error inesperado si la api devuelve un error desconocido al manejar un mensaje' do
    procesar_registro
    conector_api = sistema_fiuflix.instance_variable_get(:@conector_api)
    allow(conector_api).to receive(:obtener_mi_lista_para).and_raise(ErrorInesperadoApiError)

    respuesta = sistema_fiuflix.manejar_mensaje(1, '¿Qué tengo en mi lista?')

    expect(respuesta.generar).to eq('¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')
  end

  it 'deberia responder con mensaje de mucha demanda si la IA no esta disponible al interpretar un mensaje' do
    procesar_registro
    proveedor_ia = sistema_fiuflix.instance_variable_get(:@proveedor_ia)
    allow(proveedor_ia).to receive(:interpretar_intencion).and_raise(IaNoDisponibleError)

    respuesta = sistema_fiuflix.manejar_mensaje(1, 'Che, avisale a @ana que vea Inception')

    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_mucha_demanda.generar)
  end

  it 'deberia responder mensaje con tipos de sugerencias cuando un usuario disponible los consulta' do
    procesar_registro
    mensaje = '¿Qué tipos de sugerencias ofrecen?'
    respuesta_esperada = <<~TEXT
      ¡En FiuFlix 🎬 tu entretenimiento es nuestra prioridad #1!

      Podemos ofrecerte las siguientes sugerencias personalizadas:

      🌧️ Solo quiero distender: Ideal si no querés pensar qué ver hoy, nos basamos en el clima

      👀 Quiero salir de mi zona de confort: Ideal para descubrir nuevo contenido

      😉 Hoy elige... Ideal para tu próxima cita
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder mensaje con sugerencias para "Solo quiero distender" cuando un usuario disponible lo consulta' do
    procesar_registro
    mensaje = 'Quiero distenderme'
    respuesta_esperada = <<~TEXT
      ¡Genial 😁! El contenido sugerido para distender hoy es...
      1. El Padrino
      2. La Vida es Bella
      3. El Pianista

      ¡Que lo disfrutes ⚡!
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder que no hay nada para sugerir cuando la api no puede obtener sugerencias' do
    conector = ConectorApiMock.new
    allow(conector).to receive(:obtener_sugerencia_solo_quiero_distender_para).and_raise(SugerenciasNoDisponiblesError)
    sistema = SistemaFiuFlix.new(conector, ProveedorIAMock.new)
    sistema.manejar_mensaje(1, 'Hola, buenas tardes')
    sistema.manejar_mensaje(1, 'usuario@ejemplo.com Juan Pérez')

    respuesta = sistema.manejar_mensaje(1, 'Quiero distenderme')

    expect(respuesta.generar).to eq('No tengo nada para sugerirte hoy 😢')
  end

  it 'deberia responder que no hay nada para sugerir cuando la api no devuelve sugerencias' do
    conector = ConectorApiMock.new
    allow(conector).to receive(:obtener_sugerencia_solo_quiero_distender_para).and_return([])
    sistema = SistemaFiuFlix.new(conector, ProveedorIAMock.new)
    sistema.manejar_mensaje(1, 'Hola, buenas tardes')
    sistema.manejar_mensaje(1, 'usuario@ejemplo.com Juan Pérez')

    respuesta = sistema.manejar_mensaje(1, 'Quiero distenderme')

    expect(respuesta.generar).to eq('No tengo nada para sugerirte hoy 😢')
  end

  it 'deberia preguntar de que tipo de contenido quiere novedades cuando un usuario disponible las pide' do
    procesar_registro

    respuesta = sistema_fiuflix.manejar_mensaje(1, 'Quiero ver las novedades')

    expect(respuesta.generar).to eq('¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️')
    expect(respuesta.opciones).to eq([%w[Películas novedades:peliculas], %w[Series novedades:series],
                                      %w[Miniseries novedades:miniseries]])
  end

  it 'deberia responder las novedades de peliculas cuando el usuario elige peliculas' do
    procesar_registro
    respuesta_esperada = <<~TEXT
      ¡Excelente decisión! 🙂 Las novedades de películas son:
      1. Inception
      2. Interstellar
    TEXT

    expect(sistema_fiuflix.procesar_novedades(1, 'novedades:peliculas').generar).to eq(respuesta_esperada)
  end

  it 'deberia responder las novedades de series cuando el usuario elige series' do
    procesar_registro
    respuesta_esperada = <<~TEXT
      ¡Excelente decisión! 🙂 Las novedades de series son:
      1. Episodio 1: Verdades - Temporada 2 - Dark
      2. Episodio 14: Ozymandias - Temporada 5 - Breaking Bad
    TEXT

    expect(sistema_fiuflix.procesar_novedades(1, 'novedades:series').generar).to eq(respuesta_esperada)
  end

  it 'deberia responder las novedades de miniseries sin temporada cuando el usuario elige miniseries' do
    procesar_registro
    respuesta_esperada = <<~TEXT
      ¡Excelente decisión! 🙂 Las novedades de miniseries son:
      1. Episodio 1: 1:23:45 - Chernobyl
    TEXT

    expect(sistema_fiuflix.procesar_novedades(1, 'novedades:miniseries').generar).to eq(respuesta_esperada)
  end

  it 'deberia responder con error inesperado si la api esta desconectada al pedir novedades' do
    conector = ConectorApiMock.new
    allow(conector).to receive(:obtener_novedades_para).and_raise(ApiDesconectadaError)
    sistema = SistemaFiuFlix.new(conector, ProveedorIAMock.new)

    respuesta = sistema.procesar_novedades(1, 'novedades:peliculas')

    expect(respuesta.generar).to eq('¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')
  end

  it 'deberia responder con error inesperado si la api devuelve un error desconocido al pedir novedades' do
    conector = ConectorApiMock.new
    allow(conector).to receive(:obtener_novedades_para).and_raise(ErrorInesperadoApiError)
    sistema = SistemaFiuFlix.new(conector, ProveedorIAMock.new)

    respuesta = sistema.procesar_novedades(1, 'novedades:peliculas')

    expect(respuesta.generar).to eq('¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')
  end

  it 'deberia responder que no hay novedades cuando la api no tiene novedades del tipo pedido' do
    conector = ConectorApiMock.new
    allow(conector).to receive(:obtener_novedades_para).and_raise(SinNovedadesError)
    sistema = SistemaFiuFlix.new(conector, ProveedorIAMock.new)

    respuesta = sistema.procesar_novedades(1, 'novedades:peliculas')

    expect(respuesta.generar).to eq('Actualmente no tenemos novedades de este tipo de contenido. 😔')
  end

  it 'deberia enviar solicitud de calificacion pendiente al usuario' do
    procesar_registro
    sistema_fiuflix.enviar_solicitud_de_calificacion_pendiente(1)

    conector_api = sistema_fiuflix.instance_variable_get(:@conector_api)
    expect(conector_api.reenvios_de_solicitud).to eq([1])
  end

  it 'deberia responder con error inesperado si la api devuelve un error desconocido al enviar la solicitud de calificacion pendiente' do
    conector = ConectorApiMock.new
    allow(conector).to receive(:reenviar_solicitud_de_calificacion).and_raise(ErrorInesperadoApiError)
    sistema = SistemaFiuFlix.new(conector, ProveedorIAMock.new)

    respuesta = sistema.enviar_solicitud_de_calificacion_pendiente(1)

    expect(respuesta.generar).to eq('¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')
  end

  it 'deberia responder mensaje con sugerencias para "Salir de mi zona de confort" cuando un usuario disponible lo consulta' do
    procesar_registro
    mensaje = 'Quiero salir de mi zona de confort'
    respuesta_esperada = <<~TEXT
      ¡Excelente 😎! El contenido sugerido para salir de tu zona de confort hoy es...
      1. El Padrino
      2. La Vida es Bella
      3. El Pianista

      ¡Que lo disfrutes ✨!
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder que falta el otro usuario cuando se pide una sugerencia para juntarse sin indicarlo' do
    procesar_registro
    mensaje = '¡Hoy mis sugerencias las elige mi pareja!'
    respuesta_esperada = <<~TEXT
      No ingresaste el otro usuario. 😔
      ¡Recomendamos que revises la lista de sugerencias!
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder con la sugerencia para juntarse con el usuario indicado' do
    procesar_registro
    mensaje = 'Quiero que hoy elija @juan, porque tenemos un plan.'
    respuesta_esperada = <<~TEXT
      ¡Perfecto 🤩! Si vas a ver a @juan, de seguro le gustará ver Harry Potter.
      ¡Que la disfrutes 🥰!
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder que el usuario no esta registrado cuando se pide una sugerencia para juntarse con el' do
    procesar_registro
    mensaje = 'Sugerime lo que quiera @NoRegistrado...'

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq('Este usuario no se encuentra registrado. 😔')
  end

  it 'deberia responder con la ultima pelicula cuando el otro usuario no vio contenido' do
    procesar_registro
    mensaje = 'Sugerime lo que quiera @nuevo...'
    respuesta_esperada = <<~TEXT
      El usuario no ha visto ninguna película. 🤭 De todos modos, te recomendamos la última película añadida a FiuFlix:
      - El Señor de los Anillos

      ¡Que la disfrutes 🥰!
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq(respuesta_esperada)
  end

  it 'deberia responder que no hay sugerencias para juntarse cuando no hay peliculas en el catalogo' do
    procesar_registro
    mensaje = 'Sugerime lo que quiera @sinpeliculas...'

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar).to eq('No tengo nada para sugerirte hoy 😢')
  end

  it 'deberia responder que el contenido fue agregado a Mi Lista' do
    procesar_registro
    mensaje = 'Quiero agregar El Padrino a mi lista'

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar)
      .to eq('¡Buenísimo 😝! El Padrino fue agregada a tu lista 🚀')
  end

  it 'deberia responder que solo se puede agregar contenido disponible cuando el contenido no existe' do
    procesar_registro
    mensaje = 'Quiero agregar Contenido no existente a mi lista'

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar)
      .to eq('¡Solo podés agregar a tu lista contenido disponible en FiuFlix 🎥🍿! Probá con otro contenido 😁')
  end

  it 'deberia responder que el contenido ya estaba en Mi Lista' do
    procesar_registro
    mensaje = 'Quiero agregar El Padrino a mi lista'
    sistema_fiuflix.manejar_mensaje(1, mensaje)

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar)
      .to eq('¡El Padrino ya fue agregada a tu lista anteriormente ☝️🤓! ¡Que la disfrutes!')
  end

  it 'deberia responder con el listado de contenidos guardados en Mi Lista' do
    procesar_registro
    sistema_fiuflix.manejar_mensaje(1, 'Quiero agregar Inception a mi lista')
    sistema_fiuflix.manejar_mensaje(1, 'Quiero agregar Breaking Bad a mi lista')
    sistema_fiuflix.manejar_mensaje(1, 'Quiero agregar Chernobyl a mi lista')

    respuesta_esperada = <<~TEXT
      📋 Estos son los contenidos guardados en tu lista:
      1. Inception
      2. Breaking Bad
      3. Chernobyl
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, '¿Qué tengo en mi lista?').generar)
      .to eq(respuesta_esperada)
  end

  it 'deberia responder que no tiene contenidos agregados cuando consulta Mi Lista vacia' do
    procesar_registro
    mensaje = '¿Qué tengo en mi lista?'

    expect(sistema_fiuflix.manejar_mensaje(1, mensaje).generar)
      .to eq('Todavía no tenés contenidos agregados a tu lista. 📭')
  end

  it 'deberia devolver solo los contenidos de Mi Lista del usuario que consulta' do
    procesar_registro
    sistema_fiuflix.manejar_mensaje(1, 'Quiero agregar Inception a mi lista')

    sistema_fiuflix.manejar_mensaje(2, 'Hola, buenas tardes')
    sistema_fiuflix.manejar_mensaje(2, 'ana@ejemplo.com Ana Gómez')
    sistema_fiuflix.manejar_mensaje(2, 'Quiero agregar El Padrino a mi lista')

    respuesta_esperada = <<~TEXT
      📋 Estos son los contenidos guardados en tu lista:
      1. El Padrino
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(2, '¿Qué tengo en mi lista?').generar)
      .to eq(respuesta_esperada)
  end

  it 'deberia pedir que se registre cuando un usuario no registrado consulta Mi Lista' do
    respuesta = sistema_fiuflix.manejar_mensaje(1, '¿Qué tengo en mi lista?')

    expect(respuesta.generar).to eq(GeneradorMensajes.generar_mensaje_bienvenida.generar)
  end

  it 'deberia responder que el contenido fue eliminado de Mi Lista' do
    procesar_registro
    sistema_fiuflix.manejar_mensaje(1, 'Quiero agregar Inception a mi lista')

    expect(sistema_fiuflix.manejar_mensaje(1, 'Quiero eliminar Inception de mi lista').generar)
      .to eq('¡Listo 🗑️! Inception fue eliminada de tu lista')
  end

  it 'deberia responder que el contenido no se encuentra en Mi Lista al querer eliminarlo' do
    procesar_registro

    expect(sistema_fiuflix.manejar_mensaje(1, 'Quiero eliminar El Padrino de mi lista').generar)
      .to eq('Ese contenido no se encuentra en tu lista 🤔 ¡Revisá el nombre e intentá de nuevo!')
  end

  it 'deberia responder que no se indico el contenido cuando quiere eliminar de Mi Lista sin nombrarlo' do
    procesar_registro

    expect(sistema_fiuflix.manejar_mensaje(1, 'Quiero sacar algo de mi lista').generar)
      .to eq('No indicaste qué contenido querés eliminar 😅 ¡Decime el nombre y lo saco de tu lista!')
  end

  it 'deberia responder con el saludo y la lista de acciones cuando un usuario registrado saluda' do
    procesar_registro

    respuesta_esperada = <<~TEXT
      ¡Hola Juan! 😃 ¡Que bueno verte por acá! 🎬🍿

      En FiuFlix te podemos ayudar con estas cosas:

      ✨ *Sugerencias*: te recomiendo qué ver
      🆕 *Novedades*: te traigo lo último en pelis, series y miniseries
      📋 *Mi lista*: podés agregar o quitar contenido, y chusmearla por si querés elegir algo de ahí
      ⭐ *Calificar*: cada contenido que veas lo podrás puntuar, nos interesa tu opinión

      ¿Con qué querés arrancar hoy? 🚀
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, 'Buenas tardes, ¿cómo estás?').generar).to eq(respuesta_esperada)
  end

  it 'deberia responder que no entendio cuando un usuario registrado envia un mensaje desconocido' do
    procesar_registro

    respuesta_esperada = <<~TEXT
      ¡Ups! No te entendí 😅
      Saludame (por ejemplo, decime "¡Hola!" 👋) y te cuento todo lo que puedo hacer por vos 🎬🍿
    TEXT

    expect(sistema_fiuflix.manejar_mensaje(1, 'Me compré unas zapatillas nuevas').generar).to eq(respuesta_esperada)
  end

  it 'deberia agregar a Mi Lista el contenido compartido al elegir agregar' do
    procesar_registro

    respuesta = sistema_fiuflix.procesar_decision_contenido_compartido(1, 'agregar:Inception')

    expect(respuesta.generar).to eq('¡Buenísimo 😝! Inception fue agregada a tu lista 🚀')
  end

  it 'deberia informar que el contenido compartido ya estaba en Mi Lista al elegir agregar' do
    procesar_registro
    sistema_fiuflix.manejar_mensaje(1, 'Quiero agregar Inception a mi lista')

    respuesta = sistema_fiuflix.procesar_decision_contenido_compartido(1, 'agregar:Inception')

    expect(respuesta.generar).to eq('¡Inception ya fue agregada a tu lista anteriormente ☝️🤓! ¡Que la disfrutes!')
  end

  it 'no deberia agregar a Mi Lista el contenido compartido al elegir ahora no' do
    procesar_registro

    respuesta = sistema_fiuflix.procesar_decision_contenido_compartido(1, 'ahora_no:Inception')

    conector_api = sistema_fiuflix.instance_variable_get(:@conector_api)
    expect(respuesta.generar)
      .to eq('¡Está bien 👌! Si más adelante te interesa, podés buscar Inception en FiuFlix y agregarla a tu lista 📋')
    expect(conector_api.obtener_mi_lista_para(Usuario.new(1, EstadoDisponible.new))).to be_empty
  end

  it 'deberia agregar a Mi Lista el contenido compartido con dos puntos en el titulo al elegir agregar' do
    procesar_registro

    respuesta = sistema_fiuflix.procesar_decision_contenido_compartido(1, 'agregar:Star Wars: Episode V')

    expect(respuesta.generar).to eq('¡Buenísimo 😝! Star Wars: Episode V fue agregada a tu lista 🚀')
  end

  it 'deberia responder con error inesperado si la api esta desconectada al decidir sobre un contenido compartido' do
    procesar_registro
    conector_api = sistema_fiuflix.instance_variable_get(:@conector_api)
    allow(conector_api).to receive(:agregar_a_mi_lista).and_raise(ApiDesconectadaError)

    respuesta = sistema_fiuflix.procesar_decision_contenido_compartido(1, 'agregar:Inception')

    expect(respuesta.generar).to eq('¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')
  end

  it 'deberia confirmar al usuario cuando comparte un contenido exitosamente' do
    procesar_registro
    conector_api = sistema_fiuflix.instance_variable_get(:@conector_api)
    conector_api.guardar_usuario(Usuario.new(2, EstadoDisponible.new, 'ana'))

    respuesta = sistema_fiuflix.manejar_mensaje(1, 'Che, avisale a @ana que vea Inception')

    expect(respuesta.generar)
      .to eq('¡@ana recibió tu recomendación de Inception correctamente! ¡Ojalá le guste! 😋🍿')
  end

  it 'deberia informar cuando se intenta compartir sin indicar el otro usuario' do
    procesar_registro

    respuesta = sistema_fiuflix.manejar_mensaje(1, 'Quiero compartir Inception a un amigo')

    expect(respuesta.generar).to eq('No ingresaste el otro usuario. 😔')
  end

  it 'deberia informar cuando el usuario destino al compartir no esta registrado' do
    procesar_registro

    respuesta = sistema_fiuflix.manejar_mensaje(1, 'Che, avisale a @NoRegistrado que vea Inception')

    expect(respuesta.generar).to eq('Este usuario no se encuentra registrado. 😔')
  end

  it 'deberia informar cuando el contenido a compartir no existe en FiuFlix' do
    procesar_registro
    conector_api = sistema_fiuflix.instance_variable_get(:@conector_api)
    conector_api.guardar_usuario(Usuario.new(2, EstadoDisponible.new, 'ana'))

    respuesta = sistema_fiuflix.manejar_mensaje(1, 'Che, avisale a @ana que vea Contenido no existente')

    expect(respuesta.generar)
      .to eq('¡Solo podés compartir contenido disponible en FiuFlix 🎥🍿! Probá con otro contenido 😁')
  end
end
