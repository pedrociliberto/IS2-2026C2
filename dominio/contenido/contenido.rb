class Contenido
  attr_reader :identificador, :titulo, :genero, :anio, :updated_on, :created_on
  attr_accessor :id, :id_externo, :resumen

  IDENTIFICADOR_VALIDO_REGEX = /\A[A-Za-z0-9]+\z/
  MSJ_RESPONSABILIDAD_DE_SUBCLASE = 'Debe ser implementado por las subclases'.freeze

  def initialize(identificador, titulo, genero, anio)
    validar_campos(identificador, titulo, genero, anio)
    @identificador = identificador
    @titulo = titulo
    @genero = genero
    @anio = anio
  end

  def tipo
    self.class::TIPO
  end

  def coincide_con?(otro)
    titulo == otro.titulo && genero == otro.genero
  end

  def se_llama_case_insensitive?(nombre)
    titulo.casecmp?(nombre)
  end

  def completar_con_catalogo(id_externo, conector_catalogo)
    return unless @id_externo.nil?

    @id_externo = id_externo
    @resumen = conector_catalogo.resumen_de(id_externo)
  end

  def es_individualmente_visualizable?
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end

  def episodios
    []
  end

  def tiene_episodios?
    false
  end

  def reportar_likes_dislikes(repositorio_calificaciones)
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end

  private

  def validar_campos(identificador, titulo, genero, anio)
    validar_datos_obligatorios(titulo, genero, anio)
    validar_identificador(identificador)
    validar_anio(anio)
  end

  def validar_identificador(identificador)
    return if identificador =~ IDENTIFICADOR_VALIDO_REGEX

    raise IdentificadorInvalidoError
  end

  def validar_datos_obligatorios(titulo, genero, anio)
    if titulo.nil? || titulo.strip.empty? || genero.nil? || genero.strip.empty? || anio.nil?
      raise DatosObligatoriosFaltantesError
    end
  end

  def validar_anio(anio)
    return if anio.is_a?(Integer) && anio.positive?

    raise AnioInvalidoError
  end
end
