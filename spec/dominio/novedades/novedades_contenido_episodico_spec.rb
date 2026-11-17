require 'date'
require_relative '../../../dominio/novedades/novedades_contenido_episodico'
require_relative '../../../dominio/contenido/contenido_episodico/serie'
require_relative '../../../dominio/contenido/contenido_episodico/miniserie'
require_relative '../../../dominio/contenido/contenido_episodico/episodio'

describe 'NovedadesContenidoEpisodico' do
  it 'deberia obtener el episodio cargado mas recientemente de una serie' do
    serie = Serie.new('SERIE001', 'Breaking Bad', 'Drama', 2008)
    serie.agregar_episodio(Episodio.new('CAP001', 1, 'Pilot', 1, Date.new(2026, 11, 8)))
    serie.agregar_episodio(Episodio.new('CAP002', 2, 'Cat in the Bag', 1, Date.new(2026, 11, 10)))

    novedad = NovedadesContenidoEpisodico.new([serie]).obtener.first

    expect(novedad).to have_attributes(titulo: 'Breaking Bad', nombre_episodio: 'Cat in the Bag')
  end

  it 'deberia obtener el episodio cargado mas recientemente entre varias series' do
    breaking_bad = Serie.new('SERIE001', 'Breaking Bad', 'Drama', 2008)
    breaking_bad.agregar_episodio(Episodio.new('CAP001', 1, 'Pilot', 1, Date.new(2026, 11, 8)))
    the_bear = Serie.new('SERIE002', 'The Bear', 'Drama', 2022)
    the_bear.agregar_episodio(Episodio.new('CAP101', 1, 'System', 1, Date.new(2026, 11, 10)))

    novedad = NovedadesContenidoEpisodico.new([breaking_bad, the_bear]).obtener.first

    expect(novedad).to have_attributes(titulo: 'The Bear', nombre_episodio: 'System')
  end

  it 'deberia obtener el episodio cargado mas recientemente de una miniserie' do
    miniserie = Miniserie.new('MINI001', "The Queen's Gambit", 'Drama', 2020)
    miniserie.agregar_episodio(Episodio.new('CAP101', 1, 'Openings', nil, Date.new(2026, 11, 8)))
    miniserie.agregar_episodio(Episodio.new('CAP102', 2, 'Exchanges', nil, Date.new(2026, 11, 10)))

    novedad = NovedadesContenidoEpisodico.new([miniserie]).obtener.first

    expect(novedad).to have_attributes(titulo: "The Queen's Gambit", nombre_episodio: 'Exchanges')
  end

  it 'deberia obtener el episodio cargado mas recientemente entre varias miniseries' do
    queens_gambit = Miniserie.new('MINI001', "The Queen's Gambit", 'Drama', 2020)
    queens_gambit.agregar_episodio(Episodio.new('CAP101', 1, 'Openings', nil,
                                                Date.new(2026, 11, 8)))
    chernobyl = Miniserie.new('MINI002', 'Chernobyl', 'Drama', 2019)
    chernobyl.agregar_episodio(Episodio.new('CAP201', 1, '1:23:45', nil, Date.new(2026, 11, 10)))

    novedad = NovedadesContenidoEpisodico.new([queens_gambit, chernobyl]).obtener.first

    expect(novedad).to have_attributes(titulo: 'Chernobyl', nombre_episodio: '1:23:45')
  end

  it 'deberia obtener todos los episodios si hay menos de 10' do
    serie = Serie.new('SERIE001', 'Breaking Bad', 'Drama', 2008)
    (1..4).each do |numero|
      serie.agregar_episodio(Episodio.new("CAP00#{numero}", numero, "Episodio #{numero}", 1,
                                          Date.new(2026, 11, 10)))
    end

    novedades = NovedadesContenidoEpisodico.new([serie])

    expect(novedades.obtener.size).to eq(4)
  end

  it 'deberia obtener los 10 episodios cargados mas recientemente si hay mas de 10' do
    episodios_por_serie = { 'Dark' => [8, 5], 'The Bear' => [9, 5], 'Severance' => [10, 3] }
    series = episodios_por_serie.map do |titulo, (dia, cantidad)|
      serie = Serie.new("SERIE#{dia}", titulo, 'Drama', 2020)
      (1..cantidad).each do |numero|
        serie.agregar_episodio(Episodio.new("CAP#{dia}#{numero}", numero, "Episodio #{numero}", 1,
                                            Date.new(2026, 11, dia)))
      end
      serie
    end

    novedades = NovedadesContenidoEpisodico.new(series).obtener
    cantidades_obtenidas = novedades.map(&:titulo).tally

    expect(cantidades_obtenidas).to eq({ 'Severance' => 3, 'The Bear' => 5, 'Dark' => 2 })
  end

  it 'deberia obtener los 10 episodios de miniseries mas recientes si hay mas de 10' do
    episodios_por_miniserie = { 'Band of Brothers' => [8, 5], "The Queen's Gambit" => [9, 5],
                                'Chernobyl' => [10, 3] }
    miniseries = episodios_por_miniserie.map do |titulo, (dia, cantidad)|
      miniserie = Miniserie.new("MINI#{dia}", titulo, 'Drama', 2020)
      (1..cantidad).each do |numero|
        miniserie.agregar_episodio(Episodio.new("CAP#{dia}#{numero}", numero, "Episodio #{numero}",
                                                nil, Date.new(2026, 11, dia)))
      end
      miniserie
    end

    novedades = NovedadesContenidoEpisodico.new(miniseries).obtener
    cantidades_obtenidas = novedades.map(&:titulo).tally

    expect(cantidades_obtenidas).to eq({ 'Chernobyl' => 3, "The Queen's Gambit" => 5,
                                         'Band of Brothers' => 2 })
  end
end
