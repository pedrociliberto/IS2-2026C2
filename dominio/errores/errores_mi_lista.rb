class ContenidoYaEnMiListaError < StandardError
  attr_reader :contenido

  def initialize(contenido)
    @contenido = contenido
    super('El contenido ya se encuentra en tu lista')
  end
end
