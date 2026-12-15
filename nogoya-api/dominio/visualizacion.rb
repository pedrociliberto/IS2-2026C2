require_relative 'errores/errores_visualizacion'

class Visualizacion
  attr_reader :usuario, :contenido, :updated_on, :created_on
  attr_accessor :id

  def initialize(usuario, contenido)
    validar_parametros(usuario, contenido)

    @usuario = usuario
    @contenido = contenido
  end

  private

  def validar_parametros(usuario, contenido)
    validar_usuario(usuario)
    validar_contenido(contenido)
  end

  def validar_usuario(usuario)
    raise UsuarioNoRegistradoError if usuario.nil?
  end

  def validar_contenido(contenido)
    raise ContenidoNoExisteError if contenido.nil?
    raise DebeSerEpisodioError unless contenido.es_individualmente_visualizable?
  end
end
