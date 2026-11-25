class EmailInvalidoError < StandardError; end
class NombreApellidoVacioError < StandardError; end
class NombreApellidoConNumerosError < StandardError; end
class EmailYaRegistradoError < StandardError; end
class ApiDesconectadaError < StandardError; end
class ErrorInesperadoApiError < StandardError; end
class SugerenciasNoDisponiblesError < StandardError; end
class SinNovedadesError < StandardError; end
class SolicitudCalificacionNoEncontradaError < StandardError; end
class UsuarioNoRegistradoError < StandardError; end
class ContenidoNoExisteError < StandardError; end
class ContenidoNoEstaEnMiListaError < StandardError; end

class ContenidoYaEnMiListaError < StandardError
  attr_reader :titulo

  def initialize(titulo)
    @titulo = titulo
    super('El contenido ya se encuentra en tu lista')
  end
end
