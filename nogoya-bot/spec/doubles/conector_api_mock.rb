require_relative '../../dominio/novedad'
require_relative '../../dominio/sugerencia_juntarse'

class ConectorApiMock
  EMAIL_VALIDO_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i

  attr_reader :calificaciones, :reenvios_de_solicitud, :usuarios_guardados, :contenidos_compartidos

  SUGERENCIA_TRIPLE_DEFAILT = ['El Padrino', 'La Vida es Bella', 'El Pianista'].freeze
  SUGERENCIA_DEFAULT_SOLO_QUIERO_DISTENDER = SUGERENCIA_TRIPLE_DEFAILT
  SUGERNECIA_DEFAULT_SALIR_DE_CONFORT = SUGERENCIA_TRIPLE_DEFAILT
  SUGERENCIA_DEFAULT_JUNTARSE = SugerenciaJuntarse.new('Harry Potter', true)
  USER_HANDLE_NO_REGISTRADO = 'NoRegistrado'.freeze
  USER_HANDLE_SIN_CONTENIDO_VISTO = 'nuevo'.freeze
  SUGERENCIA_JUNTARSE_SIN_CONTENIDO_VISTO = SugerenciaJuntarse.new('El Señor de los Anillos', false)
  USER_HANDLE_SIN_PELICULAS_EN_CATALOGO = 'sinpeliculas'.freeze
  SUGERENCIA_JUNTARSE_SIN_PELICULAS_EN_CATALOGO = SugerenciaJuntarse.new(nil, false)
  CONTENIDO_NO_EXISTENTE = 'Contenido no existente'.freeze
  NOVEDADES_DEFAULT = {
    'peliculas' => [{ 'titulo' => 'Inception' }, { 'titulo' => 'Interstellar' }],
    'series' => [{ 'titulo' => 'Dark', 'nombre_episodio' => 'Verdades', 'episodio' => 1, 'temporada' => 2 },
                 { 'titulo' => 'Breaking Bad', 'nombre_episodio' => 'Ozymandias', 'episodio' => 14, 'temporada' => 5 }],
    'miniseries' => [{ 'titulo' => 'Chernobyl', 'nombre_episodio' => '1:23:45', 'episodio' => 1 }]
  }.freeze

  def initialize
    @usuarios = {}
    @datos_usuario = {}
    @calificaciones = []
    @reenvios_de_solicitud = []
    @usuarios_guardados = []
    @mi_lista = Hash.new { |h, k| h[k] = [] }
    @contenidos_compartidos = []
  end

  def compartir_contenido(_usuario, user_handle, nombre_contenido)
    raise UsuarioNoRegistradoError, 'El usuario no está registrado' if user_handle == USER_HANDLE_NO_REGISTRADO
    raise ContenidoNoExisteError, 'El contenido no existe' if nombre_contenido == CONTENIDO_NO_EXISTENTE

    @contenidos_compartidos << { user_handle: user_handle, nombre_contenido: nombre_contenido }
    nombre_contenido
  end

  def recuperar_usuario_con_chat_id(chat_id)
    @usuarios[chat_id]
  end

  def recuperar_datos_usuario(usuario)
    @datos_usuario[usuario.chat_id]
  end

  def guardar_usuario(usuario)
    @usuarios_guardados << usuario
    @usuarios[usuario.chat_id] = usuario
  end

  def registrar_datos_usuario(usuario, datos_registro)
    validar_datos_registro(usuario, datos_registro)
    @datos_usuario[usuario.chat_id] = datos_registro
  end

  def calificar_contenido(email, id_contenido, puntaje)
    @calificaciones << { email: email, id_contenido: id_contenido, puntaje: puntaje }
  end

  def reenviar_solicitud_de_calificacion(chat_id)
    @reenvios_de_solicitud << chat_id
  end

  def obtener_sugerencia_solo_quiero_distender_para(_usuario)
    SUGERENCIA_DEFAULT_SOLO_QUIERO_DISTENDER
  end

  def obtener_sugerencia_salir_de_confort_para(_usuario)
    SUGERNECIA_DEFAULT_SALIR_DE_CONFORT
  end

  def obtener_sugerencia_juntarse_para(_usuario, user_handle)
    raise UsuarioNoRegistradoError, 'El usuario no está registrado' if user_handle == USER_HANDLE_NO_REGISTRADO
    return SUGERENCIA_JUNTARSE_SIN_CONTENIDO_VISTO if user_handle == USER_HANDLE_SIN_CONTENIDO_VISTO
    return SUGERENCIA_JUNTARSE_SIN_PELICULAS_EN_CATALOGO if user_handle == USER_HANDLE_SIN_PELICULAS_EN_CATALOGO

    SUGERENCIA_DEFAULT_JUNTARSE
  end

  def agregar_a_mi_lista(usuario, nombre_contenido)
    raise ContenidoNoExisteError, 'El contenido no existe' if nombre_contenido == CONTENIDO_NO_EXISTENTE

    lista = @mi_lista[usuario.chat_id]
    raise ContenidoYaEnMiListaError, nombre_contenido if lista.include?(nombre_contenido)

    lista << nombre_contenido
    nombre_contenido
  end

  def eliminar_de_mi_lista(usuario, nombre_contenido)
    lista = @mi_lista[usuario.chat_id]
    raise ContenidoNoEstaEnMiListaError, 'El contenido no se encuentra en tu lista' unless lista.include?(nombre_contenido)

    lista.delete(nombre_contenido)
  end

  def obtener_mi_lista_para(usuario)
    @mi_lista[usuario.chat_id].dup
  end

  def obtener_novedades_para(_usuario, tipo)
    NOVEDADES_DEFAULT.fetch(tipo).map { |datos| Novedad.new(datos) }
  end

  private

  def validar_datos_registro(usuario, datos_registro)
    validar_email(datos_registro.email)
    validar_presencia_nombre_apellido(datos_registro.nombre, datos_registro.apellido)
    validar_sin_numeros(datos_registro.nombre, datos_registro.apellido)
    validar_email_unico(usuario, datos_registro.email)
  end

  def validar_email(email)
    return if email.to_s.match?(EMAIL_VALIDO_REGEX)

    raise EmailInvalidoError, 'Formato de correo electrónico inválido'
  end

  def validar_presencia_nombre_apellido(nombre, apellido)
    return unless nombre.to_s.strip.empty? || apellido.to_s.strip.empty?

    raise NombreApellidoVacioError, 'debe ser una cadena válida'
  end

  def validar_sin_numeros(nombre, apellido)
    return unless nombre.to_s.match?(/\d/) || apellido.to_s.match?(/\d/)

    raise NombreApellidoConNumerosError,
          'Ni el nombre ni el apellido pueden contener números'
  end

  def validar_email_unico(usuario_actual, email)
    email_normalizado = email.to_s.strip.downcase

    email_duplicado = @datos_usuario.any? do |chat_id, datos|
      chat_id != usuario_actual.chat_id && datos.email.to_s.strip.downcase == email_normalizado
    end

    return unless email_duplicado

    raise EmailYaRegistradoError, 'El correo electrónico ya está registrado'
  end
end
