class RepositorioContenidosMock
  def initialize
    @contenidos = []
  end

  def save(contenido)
    @contenidos << contenido
    contenido
  end

  def buscar_por_identificador(identificador)
    @contenidos.find { |contenido| contenido.identificador == identificador }
  end
end
