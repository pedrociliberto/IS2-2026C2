Dir[File.join(__dir__, '../../../conectores/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../../dominio/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../doubles/**/*.rb')].each { |file| require file }

describe 'SistemaReportes' do
  let(:repositorio_chats) { RepositorioChatsMock.new }
  let(:repositorio_usuarios) { RepositorioUsuariosMock.new(repositorio_chats) }
  let(:repositorio_contenidos) { RepositorioContenidosMock.new }
  let(:conector_catalogo) { ConectorCatalogoMock.new }
  let(:repositorio_visualizaciones) { RepositorioVisualizacionesMock.new }
  let(:datos_serie) { DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008) }
  let(:conector_telegram) { ConectorTelegramMock.new }
  let(:proveedor_fecha) { ProveedorFechaMock.new(Date.new(2026, 11, 10)) }
  let(:repositorio_calificaciones) { RepositorioCalificacionesMock.new }
  let(:repositorio_solicitudes_calificacion) { RepositorioSolicitudesCalificacionMock.new }
  let(:repositorio_mi_lista) { RepositorioMiListaMock.new }
  let(:sistema_usuarios) do
    SistemaUsuarios.new(repositorio_usuarios, repositorio_chats, repositorio_mi_lista,
                        repositorio_contenidos, conector_telegram)
  end
  let(:sistema_catalogo) do
    SistemaCatalogo.new(repositorio_contenidos, conector_catalogo, proveedor_fecha)
  end
  let(:sistema_visualizaciones) do
    SistemaVisualizaciones.new(repositorio_usuarios, repositorio_contenidos,
                               repositorio_visualizaciones, repositorio_solicitudes_calificacion,
                               conector_telegram)
  end
  let(:sistema_calificaciones) do
    SistemaCalificaciones.new(repositorio_usuarios, repositorio_contenidos,
                              repositorio_solicitudes_calificacion, repositorio_calificaciones,
                              conector_telegram)
  end
  let(:sistema) { SistemaReportes.new(repositorio_contenidos, repositorio_calificaciones) }

  it 'deberia retornar un reporte de un contenido con calificaciones' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema_calificaciones.calificar('juan@mail.com', 'PELI001', 4)

    reporte = sistema.armar_reporte_para('PELI001')
    reporte_esperado = ReporteLikesDislikes.new(sistema_catalogo.buscar_contenido('PELI001'), 1, 0)
    expect(reporte).to eq(reporte_esperado)
  end

  it 'deberia rechazar armar el reporte de un capitulo' do
    sistema_catalogo.cargar_episodio_de_serie(datos_serie,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    expect do
      sistema.armar_reporte_para('EP001')
    end.to raise_error(ReporteSoloDeObrasError,
                       'El reporte es solo de películas, series y miniseries')
  end

  it 'deberia armar el reporte de todos los contenidos ordenado por tipo' do
    datos_miniserie = DatosContenido.new('MINI001', 'Gambito de Dama', 'Drama', 2020)
    sistema_catalogo.cargar_episodio_de_miniserie(datos_miniserie,
                                                  DatosEpisodio.new('MEP001', 1, 'Aperturas', nil))
    sistema_catalogo.cargar_episodio_de_serie(datos_serie,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    reportes = sistema.armar_reporte

    expect(reportes.map(&:identificador_contenido)).to eq(%w[PELI001 SER001 MINI001])
  end
end
