require 'integration_helper'
require_relative '../../dominio/contenido/pelicula'
require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/miniserie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'
require_relative '../../persistencia/repositorio_contenidos'

describe 'RepositorioContenidos', :integration do
  let(:repositorio) { RepositorioContenidos.new }

  it 'deberia guardar una película y recuperarla por su identificador' do
    repositorio.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                  Date.new(2020, 1, 1)))

    pelicula = repositorio.buscar_por_identificador('PELI001')

    expect(pelicula).to be_a(Pelicula)
    expect(pelicula).to have_attributes(identificador: 'PELI001', titulo: 'Inception',
                                        genero: 'Ciencia ficción', anio: 2010,
                                        fecha_carga: Date.new(2020, 1, 1))
  end

  it 'deberia guardar y recuperar el identificador externo y el resumen de un contenido' do
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
    pelicula.id_externo = 'tt1375666'
    pelicula.resumen = 'Un ladrón que roba secretos a través de los sueños'
    repositorio.save(pelicula)

    recuperada = repositorio.buscar_por_identificador('PELI001')

    expect(recuperada).to have_attributes(id_externo: 'tt1375666',
                                          resumen: pelicula.resumen)
  end

  it 'deberia guardar una serie y recuperarla por su identificador' do
    repositorio.save(Serie.new('SER001', 'El Mentalista', 'Policial', 2008))

    serie = repositorio.buscar_por_identificador('SER001')

    expect(serie).to be_a(Serie)
    expect(serie).to have_attributes(identificador: 'SER001', titulo: 'El Mentalista',
                                     genero: 'Policial', anio: 2008)
  end

  it 'deberia guardar una miniserie y recuperarla por su identificador' do
    repositorio.save(Miniserie.new('MINI001', 'Gambito de Dama', 'Drama', 2020))

    miniserie = repositorio.buscar_por_identificador('MINI001')

    expect(miniserie).to be_a(Miniserie)
    expect(miniserie).to have_attributes(identificador: 'MINI001', titulo: 'Gambito de Dama',
                                         genero: 'Drama', anio: 2020)
  end

  it 'deberia recuperar una serie con sus episodios' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1)))
    repositorio.save(serie)

    serie_recuperada = repositorio.buscar_por_identificador('SER001')

    expect(serie_recuperada.episodios.map(&:identificador)).to eq(['EP003'])
  end

  it 'deberia guardar una serie con sus episodios' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1)))

    repositorio.save(serie)

    serie_recuperada = repositorio.buscar_por_identificador('SER001')
    expect(serie_recuperada.episodios.map(&:identificador)).to eq(['EP003'])
  end

  it 'no deberia duplicar los episodios ya guardados al volver a guardar la serie' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP001', 1, 'Pilot', 1, Date.new(2020, 1, 1)))
    repositorio.save(serie)
    serie_recuperada = repositorio.buscar_por_identificador('SER001')
    serie_recuperada.agregar_episodio(Episodio.new('EP002', 2, 'Red Hair and Silver Tape', 1,
                                                   Date.new(2020, 1, 1)))

    repositorio.save(serie_recuperada)

    episodios = repositorio.buscar_por_identificador('SER001').episodios
    expect(episodios.map(&:identificador)).to eq(%w[EP001 EP002])
  end

  it 'deberia guardar una miniserie con sus episodios' do
    miniserie = Miniserie.new('MINI001', 'Gambito de Dama', 'Drama', 2020)
    miniserie.agregar_episodio(Episodio.new('MEP004', 4, 'Medio juego', nil, Date.new(2020, 1, 1)))

    repositorio.save(miniserie)

    miniserie_recuperada = repositorio.buscar_por_identificador('MINI001')
    expect(miniserie_recuperada.episodios.map(&:identificador)).to eq(['MEP004'])
  end

  it 'deberia indicar que un identificador está en uso si es de un contenido' do
    repositorio.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                  Date.new(2020, 1, 1)))

    expect(repositorio.identificador_en_uso?('PELI001')).to be(true)
  end

  it 'deberia indicar que un identificador está en uso si es de un episodio' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1)))
    repositorio.save(serie)

    expect(repositorio.identificador_en_uso?('EP003')).to be(true)
  end

  it 'deberia buscar un episodio de una serie por su identificador' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1)))
    repositorio.save(serie)

    episodio = repositorio.buscar_episodio('EP003')

    expect(episodio).to have_attributes(identificador: 'EP003', numero: 3)
  end

  it 'deberia buscar un contenido o un episodio por su identificador' do
    repositorio.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                  Date.new(2020, 1, 1)))
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1)))
    repositorio.save(serie)

    expect(repositorio.buscar_contenido_o_episodio('PELI001')).to be_a(Pelicula)
    expect(repositorio.buscar_contenido_o_episodio('EP003')).to be_a(Episodio)
  end

  it 'deberia obtener solo las peliculas' do
    repositorio.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                  Date.new(2026, 11, 10)))
    repositorio.save(Serie.new('SER001', 'El Mentalista', 'Policial', 2008))

    peliculas = repositorio.obtener_por_tipo(Pelicula::TIPO)

    expect(peliculas.map(&:identificador)).to eq(['PELI001'])
  end

  it 'deberia obtener solo las series con sus episodios' do
    repositorio.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                  Date.new(2026, 11, 10)))
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP001', 1, 'Pilot', 1, Date.new(2026, 11, 10)))
    repositorio.save(serie)

    series = repositorio.obtener_por_tipo(Serie::TIPO)

    expect(series.map(&:identificador)).to eq(['SER001'])
    expect(series.first.episodios.map(&:identificador)).to eq(['EP001'])
  end

  it 'deberia obtener solo las miniseries con sus episodios' do
    repositorio.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                  Date.new(2026, 11, 10)))
    repositorio.save(Serie.new('SER001', 'El Mentalista', 'Policial', 2008))
    miniserie = Miniserie.new('MINI001', 'Chernobyl', 'Drama', 2019)
    miniserie.agregar_episodio(Episodio.new('CAP101', 1, '1:23:45', nil, Date.new(2026, 11, 10)))
    repositorio.save(miniserie)

    miniseries = repositorio.obtener_por_tipo(Miniserie::TIPO)

    expect(miniseries.map(&:identificador)).to eq(['MINI001'])
    expect(miniseries.first.episodios.map(&:identificador)).to eq(['CAP101'])
  end

  it 'deberia buscar un contenido por su título' do
    repositorio.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                  Date.new(2020, 1, 1)))
    repositorio.save(Serie.new('SER001', 'El Mentalista', 'Policial', 2008))

    contenido = repositorio.buscar_por_titulo('El Mentalista')

    expect(contenido).to have_attributes(identificador: 'SER001')
  end
end
