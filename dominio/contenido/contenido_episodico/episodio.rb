require_relative '../contenido'
require_relative '../../errores/errores_contenido'

class Episodio < Contenido
  attr_reader :numero, :nombre, :temporada, :fecha_carga
  attr_accessor :titulo_completo, :contenido_id

  def self.crear_para(datos_episodio, fecha_carga, repositorio_contenidos)
    en_uso = repositorio_contenidos.identificador_en_uso?(datos_episodio.identificador)
    raise EpisodioYaRegistradoError if en_uso

    new(datos_episodio.identificador, datos_episodio.numero, datos_episodio.nombre,
        datos_episodio.temporada, fecha_carga)
  end

  def initialize(identificador, numero, nombre, temporada, fecha_carga)
    validar_datos_obligatorios(numero, nombre)
    super(identificador)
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

  def validar_datos_obligatorios(numero, nombre)
    return unless numero.nil? || nombre.nil? || nombre.strip.empty?

    raise DatosObligatoriosFaltantesError
  end
end
