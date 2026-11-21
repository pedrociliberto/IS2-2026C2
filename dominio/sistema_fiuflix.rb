require_relative 'errores/errores_contenido'
require_relative 'errores/errores_calificacion'
require_relative 'agrupadores/repositorios_usuario'
require_relative 'agrupadores/repositorios_contenido'
require_relative 'agrupadores/conectores_fiuflix'
require_relative 'novedades/novedades_peliculas'
require_relative 'novedades/novedades_contenido_episodico'

class SistemaFiuFlix
  def initialize(repositorios_usuario, repositorios_contenido, conectores)
    @repositorio_usuarios = repositorios_usuario.usuarios
    @repositorio_chats = repositorios_usuario.chats
    @repositorio_mi_lista = repositorios_usuario.mi_lista
    @repositorio_contenidos = repositorios_contenido.contenidos
    @repositorio_visualizaciones = repositorios_contenido.visualizaciones
    @repositorio_solicitudes_calificacion = repositorios_contenido.solicitudes_calificacion
    @repositorio_calificaciones = repositorios_contenido.calificaciones
    @conector_catalogo = conectores.catalogo
    @conector_telegram = conectores.telegram
    @conector_clima = conectores.clima
    @proveedor_fecha = conectores.fecha
  end

  def registrar_visualizacion(email, id_contenido)
    usuario = @repositorio_usuarios.buscar_por_email(email)
    contenido = @repositorio_contenidos.buscar_contenido_o_episodio(id_contenido)
    visualizacion = Visualizacion.new(usuario, contenido)
    enviar_solicitud_de_calificacion(usuario, contenido)
    @repositorio_visualizaciones.save(visualizacion)
  end

  def calificar(email, id_contenido, puntaje)
    usuario = recuperar_usuario(email)
    contenido = recuperar_contenido(id_contenido)
    solicitud = @repositorio_solicitudes_calificacion.buscar_por_usuario_y_contenido(usuario,
                                                                                     id_contenido)
    raise SolicitudCalificacionNoExisteError if solicitud.nil?

    calificacion = @repositorio_calificaciones.buscar_por_usuario_y_contenido(usuario, id_contenido)
    if calificacion.nil?
      calificacion = Calificacion.new(usuario, contenido, puntaje)
    else
      calificacion.cambiar_puntaje(puntaje)
    end
    @repositorio_calificaciones.save(calificacion)
    eliminar_solicitud_de_calificacion(solicitud)
    calificacion
  end

  def calificaciones_de(email)
    usuario = recuperar_usuario(email)
    @repositorio_calificaciones.buscar_por_usuario(usuario)
  end

  def calificacion_de(email, id_contenido)
    usuario = recuperar_usuario(email)
    recuperar_contenido(id_contenido)
    @repositorio_calificaciones.buscar_por_usuario_y_contenido(usuario, id_contenido)
  end

  def mi_lista_de(email)
    usuario = recuperar_usuario(email)
    @repositorio_mi_lista.buscar_por_usuario(usuario)
  end

  def agregar_a_mi_lista(email, nombre_contenido)
    usuario = recuperar_usuario(email)
    contenido = recuperar_contenido_por_nombre_case_insensitive(nombre_contenido)
    mi_lista = @repositorio_mi_lista.buscar_por_usuario(usuario)
    mi_lista.agregar(contenido)
    @repositorio_mi_lista.save(mi_lista)
    contenido
  end

  def visualizaciones_de(email)
    usuario = recuperar_usuario(email)
    @repositorio_visualizaciones.buscar_por_usuario(usuario)
  end

  def visualizaciones
    @repositorio_visualizaciones.all
  end

  def guardar_chat(chat_id, estado, user_handle = nil)
    chat = recuperar_chat(chat_id)
    chat.actualizar_estado(estado)
    chat.actualizar_user_handle(user_handle) unless user_handle.nil?
    @repositorio_chats.save(chat)
  end

  def buscar_chat(chat_id)
    @repositorio_chats.buscar_por_chat_id(chat_id)
  end

  def reenviar_solicitud_de_calificacion_pendiente(chat_id)
    usuario = @repositorio_usuarios.buscar_por_chat_id(chat_id) || raise(UsuarioNoRegistradoError)
    solicitud = obtener_solicitudes_de_calificacion_pendientes_para(usuario).first
    raise SinSolicitudesCalificacionPendientesError if solicitud.nil?

    solicitud.enviar_notificacion(@conector_telegram)
    solicitud
  end

  def registrar_usuario(chat_id, nombre, apellido, email, estado)
    chat = recuperar_chat(chat_id)
    chat.actualizar_estado(estado)
    usuario = Usuario.crear_para(email, chat, nombre, apellido, @repositorio_usuarios)
    guardar_usuario(usuario)
  end

  def crear_usuario(email, chat_id, nombre, apellido, user_handle = nil)
    chat = recuperar_chat(chat_id)
    chat.actualizar_user_handle(user_handle) unless user_handle.nil?
    usuario = Usuario.crear_para(email, chat, nombre, apellido,
                                 @repositorio_usuarios)
    guardar_usuario(usuario)
    usuario
  end

  def buscar_usuario(chat_id)
    @repositorio_usuarios.buscar_por_chat_id(chat_id)
  end

  def usuarios
    @repositorio_usuarios.all
  end

  def buscar_contenido(identificador)
    @repositorio_contenidos.buscar_por_identificador(identificador)
  end

  def cargar_episodio_de_serie(datos_serie, datos_episodio)
    serie = Serie.obtener_para(datos_serie, @repositorio_contenidos)
    serie.completar_con_catalogo(datos_serie.id_externo, @conector_catalogo)
    episodio = Episodio.crear_para(datos_episodio, fecha_actual, @repositorio_contenidos)
    cargar_episodio(serie, episodio)
  end

  def cargar_episodio_de_miniserie(datos_miniserie, datos_episodio)
    miniserie = Miniserie.obtener_para(datos_miniserie, @repositorio_contenidos)
    episodio = Episodio.crear_para(DatosEpisodio.new(datos_episodio.identificador,
                                                     datos_episodio.numero,
                                                     datos_episodio.nombre, nil),
                                   fecha_actual, @repositorio_contenidos)
    cargar_episodio(miniserie, episodio)
  end

  def cargar_pelicula(identificador, titulo, genero, anio, id_externo = nil)
    datos = DatosContenido.new(identificador, titulo, genero, anio, id_externo)
    pelicula = Pelicula.crear_para(datos, fecha_actual, @repositorio_contenidos)
    pelicula.completar_con_catalogo(id_externo, @conector_catalogo)
    guardar_contenido(pelicula)
  end

  def armar_reporte_para(id_contenido)
    contenido = recuperar_contenido(id_contenido)
    contenido.reportar_likes_dislikes(@repositorio_calificaciones)
  end

  def novedades_para(tipo)
    contenidos = @repositorio_contenidos.obtener_por_tipo(tipo)
    clases_de_novedades.fetch(tipo).new(contenidos).obtener
  end

  def armar_reporte
    contenidos_por_tipo = @repositorio_contenidos.all.group_by(&:tipo)
    orden_de_tipos_en_reporte
      .flat_map { |tipo| contenidos_por_tipo.fetch(tipo, []) }
      .map { |contenido| contenido.reportar_likes_dislikes(@repositorio_calificaciones) }
  end

  def obtener_sugerencias_para_distenderse(email)
    usuario = recuperar_usuario(email)
    sugerir_para(usuario) do |contenidos, vistos|
      SugerenciaDistender.sugerir(contenidos, vistos, @conector_clima.lloviendo?)
    end
  end

  def obtener_sugerencias_salir_de_confort(email)
    usuario = recuperar_usuario(email)
    sugerir_para(usuario) do |contenidos, vistos|
      SugerenciaSalirDeConfort.sugerir(contenidos, vistos)
    end
  end

  def obtener_sugerencia_para_juntarse(_email, user_handle_otro_usuario)
    otro_usuario = recuperar_usuario_por_user_handle(user_handle_otro_usuario)
    sugerir_para(otro_usuario) do |contenidos, vistos|
      calificaciones = @repositorio_calificaciones.buscar_por_usuario(otro_usuario)
      SugerenciaJuntarse.sugerir(contenidos, vistos, calificaciones)
    end
  end

  private

  def fecha_actual
    @proveedor_fecha.hoy
  end

  def clases_de_novedades
    { Pelicula::TIPO => NovedadesPeliculas,
      Serie::TIPO => NovedadesContenidoEpisodico,
      Miniserie::TIPO => NovedadesContenidoEpisodico }
  end

  def orden_de_tipos_en_reporte
    [Pelicula::TIPO, Serie::TIPO, Miniserie::TIPO]
  end

  def cargar_episodio(contenido, episodio)
    contenido.agregar_episodio(episodio)
    guardar_contenido(contenido)
  end

  def recuperar_chat(chat_id)
    @repositorio_chats.buscar_por_chat_id(chat_id) || Chat.new(chat_id)
  end

  def recuperar_usuario(email)
    @repositorio_usuarios.buscar_por_email(email) || raise(UsuarioNoRegistradoError)
  end

  def recuperar_usuario_por_user_handle(user_handle)
    raise ArgumentError if user_handle.nil? || user_handle.strip.empty?

    handle_normalizado = Chat.normalizar_user_handle(user_handle)
    chat = @repositorio_chats.buscar_por_user_handle(handle_normalizado) ||
           raise(UsuarioNoRegistradoError)
    @repositorio_usuarios.buscar_por_chat_id(chat.chat_id)
  end

  def recuperar_contenido(identificador)
    @repositorio_contenidos.buscar_contenido_o_episodio(identificador) ||
      raise(ContenidoNoExisteError)
  end

  def guardar_usuario(usuario)
    @repositorio_usuarios.save(usuario)
  end

  def guardar_contenido(contenido)
    @repositorio_contenidos.save(contenido)
  end

  def enviar_solicitud_de_calificacion(usuario, contenido)
    pendientes = obtener_solicitudes_de_calificacion_pendientes_para(usuario)
    return if hay_solicitud_pendiente_con_identificador?(pendientes, contenido.identificador)

    solicitud_calificacion = SolicitudCalificacion.new(usuario, contenido)
    @repositorio_solicitudes_calificacion.save(solicitud_calificacion)
    return unless pendientes.empty?

    enviar_solicitud(solicitud_calificacion)
  end

  def eliminar_solicitud_de_calificacion(solicitud)
    @repositorio_solicitudes_calificacion.destroy(solicitud)
    pendientes = obtener_solicitudes_de_calificacion_pendientes_para(solicitud.usuario)
    actualizar_estado(solicitud.usuario, :disponible) if pendientes.empty?
  end

  def enviar_solicitud(solicitud)
    solicitud.enviar_notificacion(@conector_telegram)
    actualizar_estado(solicitud.usuario, :calificando)
  end

  def actualizar_estado(usuario, estado)
    usuario.actualizar_estado(estado)
    guardar_usuario(usuario)
  end

  def sugerir_para(usuario)
    contenidos = @repositorio_contenidos.all
    vistos = contenidos_vistos_por(usuario, contenidos)
    yield(contenidos, vistos)
  end

  def contenidos_vistos_por(usuario, contenidos)
    ids_vistos = @repositorio_visualizaciones.buscar_por_usuario(usuario)
                                             .map { |v| v.contenido.identificador }
                                             .to_set
    contenidos.select { |c| contenido_visto?(c, ids_vistos) }
  end

  def contenido_visto?(contenido, ids_vistos)
    return ids_vistos.include?(contenido.identificador) if contenido.tipo == Pelicula::TIPO

    contenido.episodios.any? { |e| ids_vistos.include?(e.identificador) }
  end

  def obtener_solicitudes_de_calificacion_pendientes_para(usuario)
    @repositorio_solicitudes_calificacion
      .recuperar_por_usuario_en_orden_de_creacion(usuario)
  end

  def recuperar_contenido_por_nombre_case_insensitive(nombre_contenido)
    @repositorio_contenidos.all.find do |c|
      c.se_llama_case_insensitive?(nombre_contenido)
    end || raise(ContenidoNoExisteError)
  end

  def hay_solicitud_pendiente_con_identificador?(pendientes, identificador)
    pendientes.any? { |solicitud| solicitud.contenido.identificador == identificador }
  end
end
