require_relative 'errores/errores_contenido'

class SistemaFiuFlix
  def initialize(repositorio_usuarios, repositorio_chats, repositorio_contenidos,
                 conector_catalogo)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_chats = repositorio_chats
    @repositorio_contenidos = repositorio_contenidos
    @conector_catalogo = conector_catalogo
  end

  def guardar_chat(chat_id, estado)
    chat = recuperar_chat(chat_id)
    chat.actualizar_estado(estado)
    @repositorio_chats.save(chat)
  end

  def buscar_chat(chat_id)
    @repositorio_chats.buscar_por_chat_id(chat_id)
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
    completar_con_catalogo(serie, datos_serie.id_externo) if serie.id_externo.nil?
    episodio = Episodio.crear_para(datos_episodio.identificador, datos_episodio.numero,
                                   datos_episodio.nombre, datos_episodio.temporada,
                                   @repositorio_contenidos)
    cargar_episodio(serie, episodio)
  end

  def cargar_episodio_de_miniserie(datos_miniserie, datos_episodio)
    miniserie = Miniserie.obtener_para(datos_miniserie.identificador, datos_miniserie.titulo,
                                       datos_miniserie.genero, datos_miniserie.anio,
                                       @repositorio_contenidos)
    episodio = Episodio.crear_para(datos_episodio.identificador, datos_episodio.numero,
                                   datos_episodio.nombre, nil, @repositorio_contenidos)
    cargar_episodio(miniserie, episodio)
  end

  def cargar_pelicula(identificador, titulo, genero, anio, id_externo = nil)
    pelicula = Pelicula.crear_para(identificador, titulo, genero, anio, @repositorio_contenidos)
    completar_con_catalogo(pelicula, id_externo)
    guardar_contenido(pelicula)
  end

  private

  def completar_con_catalogo(contenido, id_externo)
    contenido.id_externo = id_externo
    contenido.resumen = @conector_catalogo.resumen_de(id_externo)
  end

  def cargar_episodio(contenido, episodio)
    contenido.agregar_episodio(episodio)
    guardar_contenido(contenido)
  end

  def recuperar_chat(chat_id)
    buscar_chat(chat_id) || Chat.new(chat_id)
  end

  def guardar_usuario(usuario)
    @repositorio_usuarios.save(usuario)
  end

  def guardar_contenido(contenido)
    @repositorio_contenidos.save(contenido)
  end
end
