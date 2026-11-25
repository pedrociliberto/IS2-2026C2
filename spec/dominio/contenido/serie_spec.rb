require_relative '../../../dominio/contenido/contenido_episodico/serie'
require_relative '../../../dominio/contenido/datos_contenido'
require_relative '../../../dominio/contenido/episodio'
require_relative '../../../dominio/errores/errores_contenido'
require_relative '../../doubles/repositorio_contenidos_mock'
require_relative '../../../dominio/usuario'
require_relative '../../../dominio/calificacion'
require_relative '../../doubles/repositorio_calificaciones_mock'

describe 'Serie' do
  let(:repositorio_contenidos) { RepositorioContenidosMock.new }
  let(:repositorio_calificaciones) { RepositorioCalificacionesMock.new }
  let(:usuario) { Usuario.new('juan@mail.com', 123, 'Juan', 'Perez') }
  let(:serie) { Serie.new('SER001', 'El Mentalista', 'Policial', 2008) }
  let(:episodio1) { Episodio.new('EP001', 1, 'Pilot', 1, Date.new(2020, 1, 1)) }
  let(:episodio2) { Episodio.new('EP002', 2, 'Red Hair and Silver Tape', 1, Date.new(2020, 1, 1)) }

  it 'deberia crearse con su identificador, título, género y año' do
    expect(serie).to have_attributes(identificador: 'SER001', titulo: 'El Mentalista',
                                     genero: 'Policial', anio: 2008)
  end

  it 'deberia ser de tipo serie' do
    expect(serie.tipo).to eq('serie')
  end

  it 'deberia agregar un episodio' do
    serie.agregar_episodio(episodio1)

    expect(serie.episodios).to eq([episodio1])
  end

  it 'deberia conocer sus temporadas ordenadas y sin repetir' do
    serie.agregar_episodio(Episodio.new('EP301', 1, 'Uno', 3, Date.new(2020, 1, 1)))
    serie.agregar_episodio(Episodio.new('EP302', 2, 'Dos', 3, Date.new(2020, 1, 1)))
    serie.agregar_episodio(Episodio.new('EP101', 1, 'Pilot', 1, Date.new(2020, 1, 1)))

    expect(serie.temporadas).to eq([1, 3])
  end

  it 'deberia rechazar un episodio con identificador ya registrado' do
    serie.agregar_episodio(episodio1)

    expect { serie.agregar_episodio(Episodio.new('EP001', 2, 'Otro', 1, Date.new(2020, 1, 1))) }
      .to raise_error(EpisodioYaRegistradoError)
  end

  it 'deberia rechazar un episodio con mismo número y temporada que otro' do
    serie.agregar_episodio(episodio1)

    expect { serie.agregar_episodio(Episodio.new('EP999', 1, 'Otro', 1, Date.new(2020, 1, 1))) }
      .to raise_error(EpisodioRepetidoError)
  end

  it 'deberia obtener una serie nueva si no está registrada' do
    serie = Serie.obtener_para(DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008),
                               repositorio_contenidos)

    expect(serie).to be_a(Serie)
    expect(serie).to have_attributes(identificador: 'SER001', titulo: 'El Mentalista')
  end

  it 'deberia obtener la serie registrada si ya existe' do
    registrada = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    repositorio_contenidos.save(registrada)

    serie = Serie.obtener_para(DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008),
                               repositorio_contenidos)

    expect(serie).to equal(registrada)
  end

  it 'deberia rechazar obtener una serie registrada con otro título o género' do
    repositorio_contenidos.save(serie)

    expect do
      Serie.obtener_para(DatosContenido.new('SER001', 'Dark', 'Ciencia ficción', 2008),
                         repositorio_contenidos)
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
    episodio_sin_temporada = Episodio.new('EP001', 1, 'Pilot', nil, Date.new(2020, 1, 1))
    expect do
      serie.agregar_episodio(episodio_sin_temporada)
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'no deberia ser individualmente visualizable' do
    expect(serie.es_individualmente_visualizable?).to be false
  end

  it 'deberia reportar likes en 0 si no está caficada por completo una temporada' do
    serie.agregar_episodio(episodio1)
    serie.agregar_episodio(episodio2)

    repositorio_calificaciones.save(Calificacion.new(usuario, episodio1, 4))

    reporte_esperado = ReporteLikesDislikes.new(serie, 0, 0)
    expect(serie.reportar_likes_dislikes(repositorio_calificaciones)).to eq(reporte_esperado)
  end

  it 'deberia reportar likes en 1 si una temporada completa tiene promedio redondeado >= 4' do
    serie.agregar_episodio(episodio1)
    serie.agregar_episodio(episodio2)

    repositorio_calificaciones.save(Calificacion.new(usuario, episodio1, 4))
    repositorio_calificaciones.save(Calificacion.new(usuario, episodio2, 3))

    reporte_esperado = ReporteLikesDislikes.new(serie, 1, 0)
    expect(serie.reportar_likes_dislikes(repositorio_calificaciones)).to eq(reporte_esperado)
  end

  it 'deberia reportar dislikes en 1 si una temporada completa tiene promedio redondeado <= 2' do
    serie.agregar_episodio(episodio1)
    serie.agregar_episodio(episodio2)

    repositorio_calificaciones.save(Calificacion.new(usuario, episodio1, 1))
    repositorio_calificaciones.save(Calificacion.new(usuario, episodio2, 3))

    reporte_esperado = ReporteLikesDislikes.new(serie, 0, 1)
    expect(serie.reportar_likes_dislikes(repositorio_calificaciones)).to eq(reporte_esperado)
  end
end
