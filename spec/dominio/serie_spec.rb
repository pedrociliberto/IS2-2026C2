require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'
require_relative '../../dominio/errores/errores_contenido'
require_relative '../doubles/repositorio_contenidos_mock'

describe 'Serie' do
  it 'deberia crearse con su identificador, título, género y año' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)

    expect(serie).to have_attributes(identificador: 'SER001', titulo: 'El Mentalista',
                                     genero: 'Policial', anio: 2008)
  end

  it 'deberia ser de tipo serie' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)

    expect(serie.tipo).to eq('serie')
  end

  it 'deberia agregar un episodio' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    episodio = Episodio.new('EP003', 3, 'Red Tide', 1)

    serie.agregar_episodio(episodio)

    expect(serie.episodios).to eq([episodio])
  end

  it 'deberia conocer sus temporadas ordenadas y sin repetir' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP301', 1, 'Uno', 3))
    serie.agregar_episodio(Episodio.new('EP302', 2, 'Dos', 3))
    serie.agregar_episodio(Episodio.new('EP101', 1, 'Pilot', 1))

    expect(serie.temporadas).to eq([1, 3])
  end

  it 'deberia rechazar un episodio con identificador ya registrado' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP001', 1, 'Pilot', 1))

    expect { serie.agregar_episodio(Episodio.new('EP001', 2, 'Otro', 1)) }
      .to raise_error(EpisodioYaRegistradoError)
  end

  it 'deberia rechazar un episodio con mismo número y temporada que otro' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP001', 1, 'Pilot', 1))

    expect { serie.agregar_episodio(Episodio.new('EP999', 1, 'Otro', 1)) }
      .to raise_error(EpisodioRepetidoError)
  end

  it 'deberia obtener una serie nueva si no está registrada' do
    repositorio_contenidos = RepositorioContenidosMock.new

    serie = Serie.obtener_para('SER001', 'El Mentalista', 'Policial', 2008, repositorio_contenidos)

    expect(serie).to be_a(Serie)
    expect(serie).to have_attributes(identificador: 'SER001', titulo: 'El Mentalista')
  end

  it 'deberia obtener la serie registrada si ya existe' do
    repositorio_contenidos = RepositorioContenidosMock.new
    registrada = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    repositorio_contenidos.save(registrada)

    serie = Serie.obtener_para('SER001', 'El Mentalista', 'Policial', 2008, repositorio_contenidos)

    expect(serie).to equal(registrada)
  end

  it 'deberia rechazar obtener una serie registrada con otro título o género' do
    repositorio_contenidos = RepositorioContenidosMock.new
    repositorio_contenidos.save(Serie.new('SER001', 'El Mentalista', 'Policial', 2008))

    expect do
      Serie.obtener_para('SER001', 'Dark', 'Ciencia ficción', 2008, repositorio_contenidos)
    end.to raise_error(SerieNoCoincideError)
  end

  it 'deberia rechazar crear una serie con identificador inválido' do
    expect do
      Serie.new('SER-001', 'El Mentalista', 'Policial', 2008)
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar crear una serie sin campos obligatorios' do
    expect do
      Serie.new('SER002', '', 'Policial', 2008)
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia rechazar crear una serie con año que no es un número' do
    expect do
      Serie.new('SER003', 'El Mentalista', 'Policial', 'dos mil ocho')
    end.to raise_error(AnioInvalidoError)
  end

  it 'deberia levantar un error al agregar un episodio de serie sin temporada' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    episodio_sin_temporada = Episodio.new('EP001', 1, 'Pilot', nil)
    expect do
      serie.agregar_episodio(episodio_sin_temporada)
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'no deberia ser individualmente visualizable' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)

    expect(serie.es_individualmente_visualizable?).to be false
  end

  xit 'deberia reportar likes en 0 si no está caficada por completo una temporada' do
    repositorio_calificaciones = RepositorioCalificacionesMock.new
    usuario = Usuario.new('juan@mail.com', 123, 'Juan', 'Perez')
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    episodio1 = Episodio.new('EP001', 1, 'Pilot', 1)
    episodio2 = Episodio.new('EP002', 2, 'Red Hair and Silver Tape', 1)
    serie.agregar_episodio(episodio1)
    serie.agregar_episodio(episodio2)

    repositorio_calificaciones.save(Calificacion.new(usuario, episodio1, 4))

    reporte_esperado = ReporteLikes.new(serie, 0)
    expect(serie.reportar_likes(repositorio_calificaciones)).to eq(reporte_esperado)
  end
end
