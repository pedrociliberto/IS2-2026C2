class UsuarioNoRegistradoError < StandardError
  def initialize
    super('El usuario no está registrado')
  end
end

class ContenidoNoExisteError < ContenidoInvalidoError
  def initialize
    super('El contenido no existe')
  end
end

class DebeSerEpisodioError < ContenidoInvalidoError
  def initialize
    super('Debe ser un episodio de serie o miniserie')
  end
end
