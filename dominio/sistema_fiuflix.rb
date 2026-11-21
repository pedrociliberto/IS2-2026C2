require_relative 'errores/errores_contenido'
require_relative 'agrupadores/repositorios_usuario'
require_relative 'agrupadores/repositorios_contenido'
require_relative 'agrupadores/conectores_fiuflix'

class SistemaFiuFlix
  def initialize(repositorios_usuario, repositorios_contenido, conectores)
    @repositorio_usuarios = repositorios_usuario.usuarios
    @repositorio_chats = repositorios_usuario.chats
    @repositorio_contenidos = repositorios_contenido.contenidos
    @repositorio_visualizaciones = repositorios_contenido.visualizaciones
    @repositorio_calificaciones = repositorios_contenido.calificaciones
    @conector_clima = conectores.clima
  end

  def armar_reporte_para(id_contenido)
    contenido = recuperar_contenido(id_contenido)
    contenido.reportar_likes_dislikes(@repositorio_calificaciones)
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

  def orden_de_tipos_en_reporte
    [Pelicula::TIPO, Serie::TIPO, Miniserie::TIPO]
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
end
