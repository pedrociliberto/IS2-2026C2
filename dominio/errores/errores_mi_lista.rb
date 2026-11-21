class ContenidoYaEnMiListaError < StandardError
  def initialize
    super('El contenido ya se encuentra en tu lista')
  end
end
