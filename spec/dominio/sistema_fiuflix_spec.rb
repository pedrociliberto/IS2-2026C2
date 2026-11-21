Dir[File.join(__dir__, '../../conectores/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../dominio/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../doubles/**/*.rb')].each { |file| require file }

describe 'SistemaFiuFlix' do
  let(:repositorio_chats) { RepositorioChatsMock.new }
  let(:repositorio_usuarios) { RepositorioUsuariosMock.new(repositorio_chats) }
  let(:repositorio_contenidos) { RepositorioContenidosMock.new }
  let(:conector_catalogo) { ConectorCatalogoMock.new }
  let(:repositorio_visualizaciones) { RepositorioVisualizacionesMock.new }
  let(:datos_serie) { DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008) }
  let(:conector_telegram) { ConectorTelegramMock.new }
  let(:conector_clima) { ConectorClimaMock.new }
  let(:proveedor_fecha) { ProveedorFechaMock.new(Date.new(2026, 11, 10)) }
  let(:repositorio_calificaciones) { RepositorioCalificacionesMock.new }
  let(:repositorio_solicitudes_calificacion) { RepositorioSolicitudesCalificacionMock.new }
  let(:repositorio_mi_lista) { RepositorioMiListaMock.new }
  let(:sistema_usuarios) do
    SistemaUsuarios.new(repositorio_usuarios, repositorio_chats, repositorio_mi_lista,
                        repositorio_contenidos)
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
  let(:sistema) do
    SistemaFiuFlix.new(RepositoriosUsuario.new(repositorio_usuarios, repositorio_chats,
                                               repositorio_mi_lista),
                       RepositoriosContenido.new(repositorio_contenidos,
                                                 repositorio_visualizaciones,
                                                 repositorio_solicitudes_calificacion,
                                                 repositorio_calificaciones),
                       ConectoresFiuflix.new(conector_catalogo, conector_telegram, conector_clima,
                                             proveedor_fecha))
  end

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

  it 'deberia obtener sugerencia para distenderse solo con dramas si está lloviendo' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema_catalogo.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    sistema_catalogo.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', 2010)

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'Forrest Gump', 'Titanic')
    expect(sugerencias.map(&:titulo)).not_to include('Inception')
  end

  it 'deberia no ofrecer sugerencias para distenderse sin dramas si está lloviendo' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', 2010)
    sistema_catalogo.cargar_pelicula('PELI005', 'The Dark Knight', 'Acción', 2008)

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to be_empty
  end

  it 'deberia ofrecer sugerencias para distenderse de otros géneros si no está lloviendo' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', 2010)
    sistema_catalogo.cargar_pelicula('PELI005', 'The Dark Knight', 'Acción', 2008)
    sistema_catalogo.cargar_pelicula('PELI006', 'Toy Story', 'Comedia', 1995)

    conector_clima.configurar_lluvia(false)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')
    expect(sugerencias.map(&:titulo)).to include('Inception', 'The Dark Knight', 'Toy Story')
  end

  it 'deberia no ofrecer sugerencias para distenderse de dramas si no está lloviendo' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema_catalogo.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)

    conector_clima.configurar_lluvia(false)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to be_empty
  end

  it 'deberia ofrecer sugerencias con 3 películas si hay suficientes disponibles' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema_catalogo.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    datos_serie_drama = DatosContenido.new('SER001', 'The Crown', 'Drama', 2016)
    sistema_catalogo.cargar_episodio_de_serie(datos_serie_drama,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to have_attributes(size: 3)
    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'Forrest Gump', 'Titanic')
  end

  it 'deberia ofrecer sugerencias completando con series si hay menos de 3 películas disponibles' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    datos_serie_drama = DatosContenido.new('SER001', 'The Crown', 'Drama', 2016)
    sistema_catalogo.cargar_episodio_de_serie(datos_serie_drama,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to have_attributes(size: 3)
    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'Forrest Gump', 'The Crown')
  end

  it 'deberia ofrecer sugerencias completando con miniseries si hay menos de 3 películas ' \
  'y series disponibles' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    datos_serie_drama = DatosContenido.new('SER001', 'The Crown', 'Drama', 2016)
    sistema_catalogo.cargar_episodio_de_serie(datos_serie_drama,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    datos_miniserie_drama = DatosContenido.new('MINISERIE001', 'Chernobyl', 'Drama', 2019)
    sistema_catalogo.cargar_episodio_de_miniserie(datos_miniserie_drama,
                                                  DatosEpisodio.new('EP002', 1, 'Pilot', nil))

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to have_attributes(size: 3)
    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'The Crown', 'Chernobyl')
  end

  it 'deberia ofrecer sugerencias con menos de 3 contenidos si no hay suficientes disponibles' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    datos_serie_drama = DatosContenido.new('SER001', 'The Crown', 'Drama', 2016)
    sistema_catalogo.cargar_episodio_de_serie(datos_serie_drama,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to have_attributes(size: 2)
    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'The Crown')
  end

  it 'deberia lanzar error si se intenta obtener sugerencias para un usuario no registrado' do
    expect do
      sistema.obtener_sugerencias_para_distenderse('ana@mail.com')
    end.to raise_error(UsuarioNoRegistradoError)
  end

  it 'deberia obtener combinaciones variadas de 3 contenidos para distenderse' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    (1..5).each do |i|
      sistema_catalogo.cargar_pelicula("PELI00#{i}", "Drama #{i}", 'Drama', 2000 + i)
    end
    conector_clima.configurar_lluvia(true)

    combinaciones = Array.new(10) do
      sistema.obtener_sugerencias_para_distenderse('juan@mail.com').map(&:titulo).sort
    end

    expect(combinaciones).to all(have_attributes(size: 3))
    expect(combinaciones.uniq.size).to be > 1
  end

  it 'deberia no ofrecer sugerencias de peliculas ya vistas por el usuario' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema_catalogo.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI002')
    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')
    expect(sugerencias.map(&:titulo)).not_to include('El Padrino', 'Forrest Gump')
    expect(sugerencias.map(&:titulo)).to include('Titanic')
  end

  it 'deberia no ofrecer sugerencias de series ya vistas por el usuario' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    datos_serie_drama = DatosContenido.new('SER001', 'The Crown', 'Drama', 2016)
    sistema_catalogo.cargar_episodio_de_serie(datos_serie_drama,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'EP001')
    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')
    expect(sugerencias.map(&:titulo)).not_to include('El Padrino', 'The Crown')
    expect(sugerencias.map(&:titulo)).to include('Forrest Gump')
  end

  it 'deberia no ofrecer sugerencias de miniseries ya vistas por el usuario' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    datos_miniserie_drama = DatosContenido.new('MINI001', 'Chernobyl', 'Drama', 2019)
    sistema_catalogo.cargar_episodio_de_miniserie(datos_miniserie_drama,
                                                  DatosEpisodio.new('MEP001', 1, 'Pilot', nil))
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'MEP001')
    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')
    expect(sugerencias.map(&:titulo)).not_to include('El Padrino', 'The Crown')
    expect(sugerencias.map(&:titulo)).to include('Forrest Gump')
  end

  it 'deberia no ofrecer sugerencias de contenidos si el usuario ya vio todos los disponibles' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI002')
    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')
    expect(sugerencias).to be_empty
  end

  it 'deberia obtener sugerencia para salir de zona de confort con peliculas de un género que
  nunca vio' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema_catalogo.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    sistema_catalogo.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', 2010)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI004')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'Forrest Gump', 'Titanic')
    expect(sugerencias.map(&:titulo)).not_to include('Inception')
  end

  it 'deberia sugerir para salir de zona de confort a lo sumo 3 películas' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema_catalogo.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    sistema_catalogo.cargar_pelicula('PELI004', 'La Vida es Bella', 'Drama', 2010)

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.size).to be <= 3
  end

  it 'no se sugiere para salir de zona de confort el contenido que no es película' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_episodio_de_serie(datos_serie,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema_catalogo.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    sistema_catalogo.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', 2010)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI004')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to include('Forrest Gump', 'Titanic')
    expect(sugerencias.map(&:titulo)).not_to include('El Mentalista')
  end

  it 'deberia sugerir el contenido que menos vio, si vio todos los géneros' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Titanic', 'Drama', 1997)
    sistema_catalogo.cargar_pelicula('PELI003', 'Toy Story', 'Comedia', 1995)
    sistema_catalogo.cargar_pelicula('PELI004', 'Shrek', 'Comedia', 2001)
    sistema_catalogo.cargar_pelicula('PELI005', 'Mi Pobre Angelito', 'Comedia', 1990)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI002')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI003')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to include('Shrek', 'Mi Pobre Angelito')
  end

  it 'deberia dar una sugerencia vacia cuando no hay contenido que no haya visto' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias).to be_empty
  end

  it 'deberia contar series y miniseries vistas al elegir el género menos ' \
  'visto para salir de confort' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Titanic', 'Drama', 1997)
    sistema_catalogo.cargar_pelicula('PELI003', 'Toy Story', 'Comedia', 1995)
    datos_serie_comedia = DatosContenido.new('SERIE001', 'Friends', 'Comedia', 1994)
    sistema_catalogo.cargar_episodio_de_serie(datos_serie_comedia,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    datos_miniserie_comedia = DatosContenido.new('MINI001', 'The Office Especial', 'Comedia', 2003)
    sistema_catalogo.cargar_episodio_de_miniserie(datos_miniserie_comedia,
                                                  DatosEpisodio.new('MEP001', 1, 'Parte 1', nil))

    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'EP001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'MEP001')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to eq(['Titanic'])
  end

  it 'deberia sugerir el género no visto aunque haya series y miniseries vistas de otros géneros' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Toy Story', 'Comedia', 1995)
    sistema_catalogo.cargar_pelicula('PELI003', 'Pulp Fiction', 'Crimen', 1994)
    sistema_catalogo.cargar_pelicula('PELI004', 'El Señor de los Anillos', 'Fantasía', 2001)
    datos_serie_crimen = DatosContenido.new('SERIE001', 'Breaking Bad', 'Crimen', 2008)
    sistema_catalogo.cargar_episodio_de_serie(datos_serie_crimen,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    datos_miniserie_fantasia = DatosContenido.new('MINI001', 'Chernobyl', 'Fantasía', 2019)
    sistema_catalogo.cargar_episodio_de_miniserie(datos_miniserie_fantasia,
                                                  DatosEpisodio.new('MEP001', 1, '1:23:45', nil))

    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'EP001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'MEP001')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to eq(['Toy Story'])
  end

  it 'deberia obtener sugerencia para juntarse del género con más likes del otro usuario' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema_usuarios.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema_catalogo.cargar_pelicula('PELI003', 'Toy Story', 'Comedia', 1995)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI001')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI001', 5)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI002')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI002', 4)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI003')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI003', 5)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(['El Padrino', 'Forrest Gump']).to include(resultado.pelicula.titulo)
  end

  it 'deberia obtener sugerencia para juntarse sin contar calificaciones ' \
  'menores a 4 para elegir el género' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema_usuarios.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Superbad', 'Comedia', 2007)
    sistema_catalogo.cargar_pelicula('PELI003', 'Alien', 'Terror', 1979)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI001')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI001', 2)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI002')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI002', 3)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI003')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI003', 4)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula.titulo).to eq('Alien')
  end

  it 'deberia obtener sugerencia para juntarse sin contar likes de ' \
  'series o miniseries para elegir el género' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema_usuarios.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    datos_serie_drama = DatosContenido.new('SERIE001', 'Breaking Bad', 'Drama', 2008)
    sistema_catalogo.cargar_episodio_de_serie(datos_serie_drama,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Toy Story', 'Comedia', 1995)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'EP001')
    sistema_calificaciones.calificar('maria@mail.com', 'EP001', 5)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI002')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI002', 4)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula.titulo).to eq('Toy Story')
  end

  it 'deberia obtener sugerencia para juntarse de cualquier género ganador si están empatados' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema_usuarios.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_catalogo.cargar_pelicula('PELI002', 'Toy Story', 'Comedia', 1995)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI001')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI001', 5)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI002')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI002', 5)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(['El Padrino', 'Toy Story']).to include(resultado.pelicula.titulo)
  end

  it 'deberia obtener sugerencia para juntarse aunque cualquiera de los usuarios ' \
  'haya visto la película' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema_usuarios.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    sistema_catalogo.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI001')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI001', 5)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula.titulo).to eq('El Padrino')
  end

  def actualizar_fecha(fecha)
    proveedor_fecha = ProveedorFechaMock.new(fecha)
    SistemaFiuFlix.new(RepositoriosUsuario.new(repositorio_usuarios, repositorio_chats,
                                               repositorio_mi_lista),
                       RepositoriosContenido.new(repositorio_contenidos,
                                                 repositorio_visualizaciones,
                                                 repositorio_solicitudes_calificacion,
                                                 repositorio_calificaciones),
                       ConectoresFiuflix.new(conector_catalogo, conector_telegram, conector_clima,
                                             proveedor_fecha))
  end

  def catalogo_con_fecha(fecha)
    SistemaCatalogo.new(repositorio_contenidos, conector_catalogo, ProveedorFechaMock.new(fecha))
  end

  it 'deberia obtener sugerencia para juntarse aunque el otro usuario no haya ' \
  'visto nada aun, obteniendo la ultima pelicula cargada' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema_usuarios.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    catalogo_con_fecha(Date.new(2026, 11, 10))
      .cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    catalogo_con_fecha(Date.new(2026, 11, 11))
      .cargar_pelicula('PELI002', 'Toy Story', 'Comedia', 1995)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula.titulo).to eq('Toy Story')
    expect(resultado.vio_contenido).to be false
  end

  it 'deberia obtener sugerencia para juntarse aunque el otro usuario haya visto contenido ' \
  'pero no tenga likes de películas, obteniendo la ultima pelicula cargada' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema_usuarios.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    catalogo_con_fecha(Date.new(2026, 11, 10))
      .cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    catalogo_con_fecha(Date.new(2026, 11, 11))
      .cargar_pelicula('PELI002', 'Toy Story', 'Comedia', 1995)
    sistema_visualizaciones.registrar_visualizacion('maria@mail.com', 'PELI001')
    sistema_calificaciones.calificar('maria@mail.com', 'PELI001', 2)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula.titulo).to eq('Toy Story')
    expect(resultado.vio_contenido).to be true
  end

  it 'deberia obtener sugerencia para juntarse sin película si el sistema ' \
  'no tiene películas cargadas' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema_usuarios.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula).to be_nil
  end

  it 'deberia fallar al obtener sugerencia para juntarse si no se especifica el otro usuario' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema_usuarios.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')

    expect do
      sistema.obtener_sugerencia_para_juntarse('juan@mail.com', nil)
    end.to raise_error(ArgumentError)
  end

  it 'deberia fallar al obtener sugerencia para juntarse si el otro usuario ' \
  'no se encuentra en el sistema' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema_usuarios.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')

    expect do
      sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@pedro')
    end.to raise_error(UsuarioNoRegistradoError)
  end
end
