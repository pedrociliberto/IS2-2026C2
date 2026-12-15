require_relative '../../../dominio/agrupadores/repositorios_contenido'

describe 'RepositoriosContenido' do
  it 'deberia instanciase todos los repositorios de contenido' do
    repositorio_contenidos = double('RepositorioContenidos')
    repositorio_visualizaciones = double('RepositorioVisualizaciones')
    repositorio_solicitudes_calificacion = double('RepositorioSolicitudesCalificacion')
    repositorio_calificaciones = double('RepositorioCalificaciones')

    agrupador = RepositoriosContenido.new(repositorio_contenidos, repositorio_visualizaciones,
                                          repositorio_solicitudes_calificacion,
                                          repositorio_calificaciones)

    expect(agrupador.contenidos).to eq(repositorio_contenidos)
    expect(agrupador.visualizaciones).to eq(repositorio_visualizaciones)
    expect(agrupador.solicitudes_calificacion).to eq(repositorio_solicitudes_calificacion)
    expect(agrupador.calificaciones).to eq(repositorio_calificaciones)
  end
end
