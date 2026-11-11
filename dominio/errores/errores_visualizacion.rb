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
    super('Se debe notificar un capítulo, no una serie o miniserie completa')
  end
end

class MailObligatorioError < StandardError
  def initialize
    super('El mail es obligatorio')
  end
end

class ContenidoObligatorioError < StandardError
  def initialize
    super('El identificador de contenido es obligatorio')
  end
end
