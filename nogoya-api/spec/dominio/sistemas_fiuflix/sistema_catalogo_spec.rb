Dir[File.join(__dir__, '../../../conectores/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../../dominio/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../doubles/**/*.rb')].each { |file| require file }

describe 'SistemaCatalogo' do
  let(:repositorio_contenidos) { RepositorioContenidosMock.new }
  let(:conector_catalogo) { ConectorCatalogoMock.new }
  let(:proveedor_fecha) { ProveedorFechaMock.new(Date.new(2026, 11, 10)) }
  let(:datos_serie) { DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008) }
  let(:sistema) do
    SistemaCatalogo.new(repositorio_contenidos, conector_catalogo, proveedor_fecha)
  end

  it 'deberia cargar una película' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect(repositorio_contenidos.buscar_por_identificador('PELI001')).to have_attributes(
      identificador: 'PELI001', titulo: 'Inception', genero: 'Ciencia ficción', anio: 2010
    )
  end

  it 'deberia cargar una película con la fecha de carga del proveedor de fecha' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect(repositorio_contenidos.buscar_por_identificador('PELI001').fecha_carga)
      .to eq(Date.new(2026, 11, 10))
  end

  it 'deberia cargar una película con el resumen del catálogo' do
    conector_catalogo.agregar_resumen('tt1375666', 'Un ladrón que roba secretos')

    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010, 'tt1375666')

    expect(repositorio_contenidos.buscar_por_identificador('PELI001')).to have_attributes(
      id_externo: 'tt1375666', resumen: 'Un ladrón que roba secretos'
    )
  end

  it 'deberia cargar las peliculas validas de un lote e informar el error de las invalidas' do
    lote = LoteContenidos.new(2)
    lote.agregar(DatosContenido.new('PELI001', 'Inception', 'Ciencia ficción', 2010))
    lote.agregar(DatosContenido.new('PELI002', nil, 'Ciencia ficción', 2014))

    resultado = sistema.cargar_lote_peliculas(lote)

    expect(resultado).to have_attributes(procesados: 1, total_esperado: 2,
                                         errores: [DatosObligatoriosFaltantesError.new.message])
    expect(repositorio_contenidos.buscar_por_identificador('PELI001')).not_to be_nil
  end

  it 'deberia cargar los episodios validos de un lote de serie e informar los invalidos' do
    lote = LoteContenidos.new(2)
    lote.agregar(DatosCargaEpisodio.new(datos_serie, DatosEpisodio.new('EP001', 1, 'Pilot', 1)))
    lote.agregar(DatosCargaEpisodio.new(datos_serie, DatosEpisodio.new('EP001', 1, 'Pilot', 1)))

    resultado = sistema.cargar_lote_episodios_de_serie(lote)

    expect(resultado).to have_attributes(procesados: 1, total_esperado: 2,
                                         errores: [EpisodioYaRegistradoError.new.message])
    expect(sistema.buscar_contenido('SER001').episodios.size).to eq(1)
  end

  it 'deberia cargar los episodios validos de un lote de miniserie e informar los invalidos' do
    datos_miniserie = DatosContenido.new('MINI001', 'Gambito de Dama', 'Drama', 2020)
    datos_episodio = DatosEpisodio.new('MEP001', 1, 'Aperturas', nil)
    lote = LoteContenidos.new(2)
    lote.agregar(DatosCargaEpisodio.new(datos_miniserie, datos_episodio))
    lote.agregar(DatosCargaEpisodio.new(datos_miniserie, datos_episodio))

    resultado = sistema.cargar_lote_episodios_de_miniserie(lote)

    expect(resultado).to have_attributes(procesados: 1, total_esperado: 2,
                                         errores: [EpisodioYaRegistradoError.new.message])
    expect(sistema.buscar_contenido('MINI001').episodios.size).to eq(1)
  end

  it 'deberia buscar un contenido por su identificador' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect(sistema.buscar_contenido('PELI001')).to have_attributes(identificador: 'PELI001')
  end

  it 'deberia cargar un episodio de una serie no registrada' do
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP003', 3, 'Red Tide', 1))

    serie_cargada = sistema.buscar_contenido('SER001')
    expect(serie_cargada).to be_a(Serie)
    expect(serie_cargada.episodios.first).to have_attributes(identificador: 'EP003', numero: 3,
                                                             nombre: 'Red Tide', temporada: 1)
  end

  it 'deberia cargar un episodio de una serie con la fecha de carga del proveedor de fecha' do
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP003', 3, 'Red Tide', 1))

    expect(sistema.buscar_contenido('SER001').episodios.first.fecha_carga)
      .to eq(Date.new(2026, 11, 10))
  end

  it 'deberia cargar un episodio de una serie nueva con el resumen del catálogo' do
    conector_catalogo.agregar_resumen('tt1196946', 'Un mentalista ayuda a la policía')
    datos = DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008, 'tt1196946')

    sistema.cargar_episodio_de_serie(datos, DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    expect(repositorio_contenidos.buscar_por_identificador('SER001')).to have_attributes(
      id_externo: 'tt1196946', resumen: 'Un mentalista ayuda a la policía'
    )
  end

  it 'deberia conservar el resumen de una serie registrada al cargarle otro episodio' do
    conector_catalogo.agregar_resumen('tt1196946', 'Un mentalista ayuda a la policía')
    con_id_externo = DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008, 'tt1196946')
    sistema.cargar_episodio_de_serie(con_id_externo, DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP002', 2, 'Red Hair', 1))

    expect(repositorio_contenidos.buscar_por_identificador('SER001')).to have_attributes(
      id_externo: 'tt1196946', resumen: 'Un mentalista ayuda a la policía'
    )
  end

  it 'deberia cargar un episodio de una miniserie sin temporada' do
    datos_miniserie = DatosContenido.new('MINI001', 'Gambito de Dama', 'Drama', 2020)

    sistema.cargar_episodio_de_miniserie(datos_miniserie,
                                         DatosEpisodio.new('MEP004', 4, 'Medio juego', 2))

    miniserie_cargada = sistema.buscar_contenido('MINI001')
    expect(miniserie_cargada).to be_a(Miniserie)
    expect(miniserie_cargada.episodios.first).to have_attributes(identificador: 'MEP004',
                                                                 temporada: nil)
  end

  it 'deberia cargar un episodio de una miniserie con la fecha de carga del proveedor de fecha' do
    datos_miniserie = DatosContenido.new('MINI001', 'Gambito de Dama', 'Drama', 2020)

    sistema.cargar_episodio_de_miniserie(datos_miniserie,
                                         DatosEpisodio.new('MEP004', 4, 'Medio juego', nil))

    expect(sistema.buscar_contenido('MINI001').episodios.first.fecha_carga)
      .to eq(Date.new(2026, 11, 10))
  end

  it 'deberia agregar un episodio a una serie ya registrada sin duplicarla' do
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP002', 2, 'Red Hair', 1))

    serie_cargada = sistema.buscar_contenido('SER001')
    expect(serie_cargada.episodios.map(&:identificador)).to eq(%w[EP001 EP002])
  end

  it 'deberia rechazar un episodio cuya serie no coincide con la registrada' do
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    serie_distinta = DatosContenido.new('SER001', 'Dark', 'Ciencia ficción', 2008)

    expect do
      sistema.cargar_episodio_de_serie(serie_distinta, DatosEpisodio.new('EP002', 2, 'Otro', 1))
    end.to raise_error(SerieNoCoincideError)
  end

  it 'deberia rechazar una película con un identificador ya registrado' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect do
      sistema.cargar_pelicula('PELI001', 'Otra película', 'Drama', 2020)
    end.to raise_error(PeliculaYaRegistradaError, 'La película ya está registrada')
  end

  it 'deberia rechazar un episodio cuyo identificador pertenece a otro contenido' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect do
      sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('PELI001', 1, 'Pilot', 1))
    end.to raise_error(EpisodioYaRegistradoError)
  end

  it 'deberia rechazar un contenido con identificador inválido' do
    expect do
      sistema.cargar_pelicula('PELI-001', 'Inception', 'Ciencia ficción', 2010)
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar un episodio con identificador de episodio inválido' do
    expect do
      sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP-001', 1, 'Pilot', 1))
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar un episodio con identificador de serie inválido' do
    serie_invalida = DatosContenido.new('SER-001', 'El Mentalista', 'Policial', 2008)

    expect do
      sistema.cargar_episodio_de_serie(serie_invalida, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar un episodio con identificador de miniserie inválido' do
    miniserie_invalida = DatosContenido.new('MINI-001', 'Gambito de Dama', 'Drama', 2020)

    expect do
      sistema.cargar_episodio_de_miniserie(miniserie_invalida,
                                           DatosEpisodio.new('MEP001', 1, 'Pilot', 1))
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar una película con datos obligatorios faltantes' do
    expect do
      sistema.cargar_pelicula('PELI002', '', 'Ciencia ficción', 2010)
    end.to raise_error(DatosObligatoriosFaltantesError)

    expect do
      sistema.cargar_pelicula('PELI003', 'Inception', '', 2010)
    end.to raise_error(DatosObligatoriosFaltantesError)

    expect do
      sistema.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', nil)
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia rechazar un episodio con datos obligatorios faltantes' do
    expect do
      sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP005', nil, 'Pilot', 1))
    end.to raise_error(DatosObligatoriosFaltantesError)

    expect do
      sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP006', 6, '', 1))
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia rechazar un contenido con año que no es un número' do
    expect do
      sistema.cargar_pelicula('PELI005', 'Inception', 'Ciencia ficción', 'dos mil diez')
    end.to raise_error(AnioInvalidoError)

    expect do
      sistema.cargar_pelicula('PELI006', 'Inception', 'Ciencia ficción', '2010a')
    end.to raise_error(AnioInvalidoError)

    expect do
      sistema.cargar_pelicula('PELI007', 'Inception', 'Ciencia ficción', '20.10')
    end.to raise_error(AnioInvalidoError)
  end

  it 'deberia rechazar un episodio de serie sin temporada' do
    expect do
      sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP007', 7, 'Pilot', nil))
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia obtener como novedad la pelicula cargada mas recientemente' do
    repositorio_contenidos.save(Pelicula.new('PELI002', 'Interstellar', 'Ciencia ficción', 2014,
                                             Date.new(2026, 11, 8)))
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2026, 11, 10)))

    expect(sistema.novedades_para(Pelicula::TIPO).first.titulo).to eq('Inception')
  end

  it 'deberia obtener como novedades todas las peliculas si hay menos de 10' do
    repositorio_contenidos.save(Pelicula.new('PELI002', 'Interstellar', 'Ciencia ficción', 2014,
                                             Date.new(2026, 11, 8)))
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2026, 11, 10)))

    titulos = sistema.novedades_para(Pelicula::TIPO).map(&:titulo)

    expect(titulos).to eq(%w[Inception Interstellar])
  end

  it 'deberia obtener como novedades las 10 peliculas mas recientes si hay mas de 10' do
    { 8 => 5, 9 => 5, 10 => 3 }.each do |dia, cantidad|
      (1..cantidad).each do |numero|
        repositorio_contenidos.save(Pelicula.new("PELI#{dia}#{numero}", "Pelicula #{dia}-#{numero}",
                                                 'Drama', 2010, Date.new(2026, 11, dia)))
      end
    end

    novedades = sistema.novedades_para(Pelicula::TIPO)
    cantidades_obtenidas = novedades.map { |novedad| novedad.fecha_carga.day }.tally

    expect(cantidades_obtenidas).to eq({ 10 => 3, 9 => 5, 8 => 2 })
  end

  it 'deberia obtener como novedades los 10 episodios de series mas recientes si hay mas de 10' do
    episodios_por_serie = { 'Dark' => [8, 5], 'The Bear' => [9, 5], 'Severance' => [10, 3] }
    episodios_por_serie.each do |titulo, (dia, cantidad)|
      serie = Serie.new("SERIE#{dia}", titulo, 'Drama', 2020)
      (1..cantidad).each do |numero|
        serie.agregar_episodio(Episodio.new("CAP#{dia}#{numero}", numero, "Episodio #{numero}", 1,
                                            Date.new(2026, 11, dia)))
      end
      repositorio_contenidos.save(serie)
    end

    cantidades_obtenidas = sistema.novedades_para(Serie::TIPO).map(&:titulo).tally

    expect(cantidades_obtenidas).to eq({ 'Severance' => 3, 'The Bear' => 5, 'Dark' => 2 })
  end

  it 'deberia obtener como novedades los 10 episodios de miniseries mas recientes' do
    episodios_por_miniserie = { 'Band of Brothers' => [8, 5], "The Queen's Gambit" => [9, 5],
                                'Chernobyl' => [10, 3] }
    episodios_por_miniserie.each do |titulo, (dia, cantidad)|
      miniserie = Miniserie.new("MINI#{dia}", titulo, 'Drama', 2020)
      (1..cantidad).each do |numero|
        miniserie.agregar_episodio(Episodio.new("CAP#{dia}#{numero}", numero, "Episodio #{numero}",
                                                nil, Date.new(2026, 11, dia)))
      end
      repositorio_contenidos.save(miniserie)
    end

    cantidades_obtenidas = sistema.novedades_para(Miniserie::TIPO).map(&:titulo).tally

    expect(cantidades_obtenidas).to eq({ 'Chernobyl' => 3, "The Queen's Gambit" => 5,
                                         'Band of Brothers' => 2 })
  end

  it 'deberia obtener como novedad de series el episodio cargado mas recientemente' do
    serie = Serie.new('SERIE001', 'Breaking Bad', 'Drama', 2008)
    serie.agregar_episodio(Episodio.new('CAP001', 1, 'Pilot', 1, Date.new(2026, 11, 8)))
    serie.agregar_episodio(Episodio.new('CAP002', 2, 'Cat in the Bag', 1, Date.new(2026, 11, 10)))
    repositorio_contenidos.save(serie)

    novedad = sistema.novedades_para(Serie::TIPO).first

    expect(novedad).to have_attributes(titulo: 'Breaking Bad', nombre_episodio: 'Cat in the Bag')
  end

  it 'deberia obtener como novedad de miniseries el episodio cargado mas recientemente' do
    miniserie = Miniserie.new('MINI001', "The Queen's Gambit", 'Drama', 2020)
    miniserie.agregar_episodio(Episodio.new('CAP101', 1, 'Openings', nil, Date.new(2026, 11, 8)))
    miniserie.agregar_episodio(Episodio.new('CAP102', 2, 'Exchanges', nil, Date.new(2026, 11, 10)))
    repositorio_contenidos.save(miniserie)

    novedad = sistema.novedades_para(Miniserie::TIPO).first

    expect(novedad).to have_attributes(titulo: "The Queen's Gambit", nombre_episodio: 'Exchanges')
  end

  it 'deberia cargar un episodio de una miniserie nueva con el resumen del catálogo' do
    conector_catalogo.agregar_resumen('tt7366338', 'La historia del desastre nuclear de 1986')
    datos = DatosContenido.new('MINI001', 'Chernobyl', 'Drama', 2019, 'tt7366338')

    sistema.cargar_episodio_de_miniserie(datos, DatosEpisodio.new('MEP001', 1, '1:23:45', nil))

    expect(repositorio_contenidos.buscar_por_identificador('MINI001')).to have_attributes(
      id_externo: 'tt7366338', resumen: 'La historia del desastre nuclear de 1986'
    )
  end
end
