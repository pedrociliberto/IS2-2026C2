require_relative './contenido'

class ContenidoCatalogo < Contenido
  attr_reader :titulo, :genero, :anio
  attr_accessor :id_externo, :resumen

  def initialize(identificador, titulo, genero, anio)
    validar_datos_obligatorios(titulo, genero, anio)
    super(identificador)
    validar_anio(anio)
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

  def episodios
    []
  end

  def tiene_episodios?
    false
  end

  def visto_en?(_ids_vistos)
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end

  private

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
