class RepositoriosContenido
  attr_reader :contenidos, :visualizaciones, :calificaciones, :solicitudes_calificacion

  def initialize(repositorio_contenidos, repositorio_visualizaciones,
                 repositorio_solicitudes_calificacion, repositorio_calificaciones)
    @contenidos = repositorio_contenidos
    @visualizaciones = repositorio_visualizaciones
    @calificaciones = repositorio_calificaciones
    @solicitudes_calificacion = repositorio_solicitudes_calificacion
  end
end
