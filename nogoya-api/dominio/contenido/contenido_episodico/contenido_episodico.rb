require_relative '../contenido_catalogo'
require_relative '../../errores/errores_contenido'

class ContenidoEpisodico < ContenidoCatalogo
  attr_reader :episodios

  def self.obtener_para(datos_contenido, repositorio_contenidos)
    candidato = new(datos_contenido.identificador, datos_contenido.titulo,
                    datos_contenido.genero, datos_contenido.anio)
    existente = repositorio_contenidos.buscar_por_identificador(datos_contenido.identificador)
    return candidato if existente.nil?
    raise SerieNoCoincideError unless existente.coincide_con?(candidato)

    existente
  end

  def initialize(identificador, titulo, genero, anio)
    super
    @episodios = []
  end

  def agregar_episodio(episodio)
    raise EpisodioYaRegistradoError if tiene_episodio?(episodio.identificador)
    raise EpisodioRepetidoError if tiene_numero_en_temporada?(episodio.numero, episodio.temporada)

    episodio.titulo_completo = formatear_titulo_episodio(episodio)
    @episodios << episodio
  end

  def es_individualmente_visualizable?
    false
  end

  def tiene_episodios?
    true
  end

  def visto_en?(ids_vistos)
    @episodios.any? { |episodio| ids_vistos.include?(episodio.identificador) }
  end

  private

  def formatear_titulo_episodio(_episodio)
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end

  def calificaciones_para_reporte(repositorio_calificaciones)
    episodios.flat_map { |episodio| repositorio_calificaciones.buscar_por_contenido(episodio) }
  end

  def puntajes_para_reporte(calificaciones)
    calificaciones.group_by { |calificacion| calificacion.usuario.email }
                  .values
                  .filter_map { |de_un_usuario| puntaje_de_usuario(de_un_usuario) }
  end

  def puntaje_de_usuario(_calificaciones_usuario)
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end

  def promedio_redondeado(calificaciones)
    (calificaciones.sum(&:puntaje).to_f / calificaciones.size).round
  end

  def tiene_episodio?(identificador)
    @episodios.any? { |episodio| episodio.identificador == identificador }
  end

  def tiene_numero_en_temporada?(numero, temporada)
    @episodios.any? { |episodio| episodio.numero == numero && episodio.temporada == temporada }
  end
end
