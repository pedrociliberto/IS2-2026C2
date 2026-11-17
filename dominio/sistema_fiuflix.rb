require_relative 'errores/errores_contenido'
require_relative 'errores/errores_calificacion'
require_relative 'agrupadores/repositorios_usuario'
require_relative 'agrupadores/repositorios_contenido'
require_relative 'agrupadores/conectores_fiuflix'
require_relative 'novedades_peliculas'
require_relative 'novedades_contenido_episodico'

class SistemaFiuFlix
  def initialize(repositorios_usuario, repositorios_contenido, conectores)
    @repositorio_usuarios = repositorios_usuario.usuarios
    @repositorio_chats = repositorios_usuario.chats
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

  def visualizaciones_de(email)
    usuario = recuperar_usuario(email)
    @repositorio_visualizaciones.buscar_por_usuario(usuario)
  end

  def visualizaciones
    @repositorio_visualizaciones.all
  end

  def guardar_chat(chat_id, estado)
    chat = recuperar_chat(chat_id)
    chat.actualizar_estado(estado)
    @repositorio_chats.save(chat)
  end

  def buscar_chat(chat_id)
    @repositorio_chats.buscar_por_chat_id(chat_id)
  end

  def reenviar_solicitud_de_calificacion_pendiente(chat_id)
    usuario = @repositorio_usuarios.buscar_por_chat_id(chat_id) || raise(UsuarioNoRegistradoError)
    solicitud = @repositorio_solicitudes_calificacion
                .recuperar_por_usuario_en_orden_de_creacion(usuario).first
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

  def crear_usuario(email, chat_id, nombre, apellido)
    usuario = Usuario.crear_para(email, recuperar_chat(chat_id), nombre, apellido,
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
    serie = Serie.obtener_para(datos_serie.identificador, datos_serie.titulo,
                               datos_serie.genero, datos_serie.anio, @repositorio_contenidos)
    serie.completar_con_catalogo(datos_serie.id_externo, @conector_catalogo)
    episodio = Episodio.crear_para(datos_episodio.identificador, datos_episodio.numero,
                                   datos_episodio.nombre, datos_episodio.temporada, fecha_actual,
                                   @repositorio_contenidos)
    cargar_episodio(serie, episodio)
  end

  def cargar_episodio_de_miniserie(datos_miniserie, datos_episodio)
    miniserie = Miniserie.obtener_para(datos_miniserie.identificador, datos_miniserie.titulo,
                                       datos_miniserie.genero, datos_miniserie.anio,
                                       @repositorio_contenidos)
    episodio = Episodio.crear_para(datos_episodio.identificador, datos_episodio.numero,
                                   datos_episodio.nombre, nil, fecha_actual,
                                   @repositorio_contenidos)
    cargar_episodio(miniserie, episodio)
  end

  def cargar_pelicula(identificador, titulo, genero, anio, id_externo = nil)
    pelicula = Pelicula.crear_para(identificador, titulo, genero, anio, fecha_actual,
                                   @repositorio_contenidos)
    pelicula.completar_con_catalogo(id_externo, @conector_catalogo)
    guardar_contenido(pelicula)
  end

  def armar_reporte_de_likes_para(id_contenido)
    contenido = recuperar_contenido(id_contenido)
    contenido.reportar_likes(@repositorio_calificaciones)
  end

  def obtener_novedades
    peliculas = @repositorio_contenidos.obtener_por_tipo(Pelicula::TIPO)
    NovedadesPeliculas.new(peliculas).obtener
  end

  def obtener_novedades_de_series
    series = @repositorio_contenidos.obtener_por_tipo(Serie::TIPO)
    NovedadesContenidoEpisodico.new(series).obtener
  end

  def obtener_novedades_de_miniseries
    miniseries = @repositorio_contenidos.obtener_por_tipo(Miniserie::TIPO)
    NovedadesContenidoEpisodico.new(miniseries).obtener
  end

  def armar_reporte_de_likes
    contenidos_por_tipo = @repositorio_contenidos.all.group_by(&:tipo)
    orden_de_tipos_en_reporte
      .flat_map { |tipo| contenidos_por_tipo.fetch(tipo, []) }
      .map { |contenido| contenido.reportar_likes(@repositorio_calificaciones) }
  end

  def obtener_sugerencias_para_distenderse(email)
    usuario = recuperar_usuario(email)
    vistos = contenidos_vistos_por(usuario, @repositorio_contenidos.all)
    SugerenciaDistender.sugerir(@repositorio_contenidos.all, vistos,
                                @conector_clima.lloviendo?)
  end

  private

  def fecha_actual
    @proveedor_fecha.hoy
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
    pendientes = @repositorio_solicitudes_calificacion
                 .recuperar_por_usuario_en_orden_de_creacion(usuario)
    solicitud_calificacion = SolicitudCalificacion.new(usuario, contenido)
    @repositorio_solicitudes_calificacion.save(solicitud_calificacion)
    return unless pendientes.empty?

    enviar_solicitud(solicitud_calificacion)
  end

  def eliminar_solicitud_de_calificacion(solicitud)
    @repositorio_solicitudes_calificacion.destroy(solicitud)
    enviar_siguiente_solicitud_de_calificacion(solicitud.usuario)
  end

  def enviar_siguiente_solicitud_de_calificacion(usuario)
    siguiente = @repositorio_solicitudes_calificacion
                .recuperar_por_usuario_en_orden_de_creacion(usuario).first
    return actualizar_estado(usuario, :disponible) if siguiente.nil?

    enviar_solicitud(siguiente)
  end

  def enviar_solicitud(solicitud)
    solicitud.enviar_notificacion(@conector_telegram)
    actualizar_estado(solicitud.usuario, :calificando)
  end

  def actualizar_estado(usuario, estado)
    usuario.actualizar_estado(estado)
    @repositorio_usuarios.save(usuario)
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
end
