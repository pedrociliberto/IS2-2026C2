require_relative 'errores/errores_visualizacion'

class Visualizacion
  attr_reader :usuario, :contenido, :updated_on, :created_on
  attr_accessor :id

  # TODO: Borrar, no es necesario el crear_a no ser que se
  # necesiten validaciones de unicidad en su propio repositorio.
  def self.crear_para(email, id_contenido, repositorio_usuarios, repositorio_contenidos)
    validar_datos_obligatorios(email, id_contenido)

    usuario = repositorio_usuarios.buscar_por_email(email)
    raise UsuarioNoRegistradoError if usuario.nil?

    contenido = repositorio_contenidos.buscar_contenido_o_episodio(id_contenido)
    new(usuario, contenido)
  end

  def initialize(usuario, contenido)
    validar_parametros(usuario, contenido)

    @usuario = usuario
    @contenido = contenido
  end

  class << self
    def validar_datos_obligatorios(email, id_contenido)
      raise MailObligatorioError if email.nil? || email.empty?
      raise ContenidoObligatorioError if id_contenido.nil? || id_contenido.empty?
    end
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
