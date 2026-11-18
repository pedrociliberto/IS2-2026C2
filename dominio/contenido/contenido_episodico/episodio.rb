require_relative '../../errores/errores_contenido'

class Episodio
  attr_reader :identificador, :numero, :nombre, :temporada, :fecha_carga, :created_on, :updated_on
  attr_accessor :id, :titulo_completo, :contenido_id

  IDENTIFICADOR_VALIDO_REGEX = /\A[A-Za-z0-9]+\z/

  # rubocop:disable Metrics/ParameterLists
  def self.crear_para(identificador, numero, nombre, temporada, fecha_carga, repositorio_contenidos)
    en_uso = repositorio_contenidos.identificador_en_uso?(identificador)
    raise EpisodioYaRegistradoError if en_uso

    new(identificador, numero, nombre, temporada, fecha_carga)
  end
  # rubocop:enable Metrics/ParameterLists

  def initialize(identificador, numero, nombre, temporada, fecha_carga)
    validar_campos(identificador, numero, nombre)
    @identificador = identificador
    @numero = numero
    @nombre = nombre
    @temporada = temporada
    @fecha_carga = fecha_carga
  end

  def titulo
    @titulo_completo || "#{@numero}: #{@nombre}"
  end

  def reportar_likes_dislikes(_repositorio_calificaciones)
    raise ReporteSoloDeObrasError
  end

  def es_individualmente_visualizable?
    true
  end

  def validar_temporada_requerida!
    raise DatosObligatoriosFaltantesError if temporada.nil?
  end

  private

  def validar_campos(identificador, numero, nombre)
    validar_datos_obligatorios(numero, nombre)
    validar_identificador(identificador)
  end

  def validar_identificador(identificador)
    return if identificador =~ IDENTIFICADOR_VALIDO_REGEX

    raise IdentificadorInvalidoError
  end

  def validar_datos_obligatorios(numero, nombre)
    return unless numero.nil? || nombre.nil? || nombre.strip.empty?

    raise DatosObligatoriosFaltantesError
  end
end
