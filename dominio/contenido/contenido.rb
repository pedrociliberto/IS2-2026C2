class Contenido
  attr_reader :identificador, :updated_on, :created_on
  attr_accessor :id

  IDENTIFICADOR_VALIDO_REGEX = /\A[A-Za-z0-9]+\z/
  MSJ_RESPONSABILIDAD_DE_SUBCLASE = 'Debe ser implementado por las subclases'.freeze

  def initialize(identificador)
    validar_identificador(identificador)
    @identificador = identificador
  end

  def titulo
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end

  def es_individualmente_visualizable?
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end

  def pelicula?
    false
  end

  def reportar_likes_dislikes(_repositorio_calificaciones)
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end

  private

  def validar_identificador(identificador)
    return if identificador =~ IDENTIFICADOR_VALIDO_REGEX

    raise IdentificadorInvalidoError
  end
end
