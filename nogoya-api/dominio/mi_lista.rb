require_relative 'errores/errores_mi_lista'

class MiLista
  attr_reader :usuario, :contenidos, :updated_on, :created_on
  attr_accessor :id

  def initialize(usuario)
    @usuario = usuario
    @contenidos = []
  end

  def agregar(contenido)
    raise ContenidoYaEnMiListaError, contenido if contiene?(contenido)

    @contenidos << contenido
  end

  def eliminar(nombre_contenido)
    contenido = @contenidos.find { |c| c.se_llama_case_insensitive?(nombre_contenido) }
    raise ContenidoNoEstaEnMiListaError if contenido.nil?

    @contenidos.delete(contenido)
  end

  def obtener_contenidos
    @contenidos
  end

  private

  def contiene?(contenido)
    @contenidos.any? { |guardado| guardado.identificador == contenido.identificador }
  end
end
