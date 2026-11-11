require_relative 'errores/errores_visualizacion'

class Visualizacion
  attr_reader :usuario, :contenido, :updated_on, :created_on
  attr_accessor :id

  def self.crear_para(email, id_contenido, repositorio_usuarios, repositorio_contenidos)
    usuario = repositorio_usuarios.buscar_por_email(email)
    raise UsuarioNoRegistradoError if usuario.nil?

    contenido = repositorio_contenidos.buscar_contenido_o_episodio(id_contenido)
    new(usuario, contenido)
  end

  def initialize(usuario, contenido)
    @usuario = usuario
    @contenido = contenido
  end
end
