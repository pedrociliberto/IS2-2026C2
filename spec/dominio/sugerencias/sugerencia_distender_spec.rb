require_relative '../../../dominio/sugerencias/sugerencia_distender'

describe 'SugerenciaDistender' do
  let(:peli_drama1) { Pelicula.new('PELI001', 'El Padrino', 'Drama', 1972, Date.new(2020, 1, 1)) }
  let(:peli_drama2) do
    Pelicula.new('PELI002', 'Forrest Gump', 'Drama', 1994, Date.new(2020, 1, 1))
  end
  let(:peli_drama3) { Pelicula.new('PELI003', 'Titanic', 'Drama', 1997, Date.new(2020, 1, 1)) }
  let(:peli_comedia) do
    Pelicula.new('PELI004', 'Toy Story', 'Comedia', 1995, Date.new(2020, 1, 1))
  end
  let(:peli_terror) { Pelicula.new('PELI005', 'Alien', 'Terror', 1979, Date.new(2020, 1, 1)) }
  let(:peli_accion) { Pelicula.new('PELI006', 'Die Hard', 'Acción', 1988, Date.new(2020, 1, 1)) }
  let(:serie_drama) { Serie.new('SERIE001', 'The Crown', 'Drama', 2016) }
  let(:miniserie_drama) { Miniserie.new('MINISERIE001', 'Chernobyl', 'Drama', 2019) }

  let(:catalogo) do
    [peli_drama1, peli_drama2, peli_drama3, peli_comedia, peli_terror, peli_accion, serie_drama,
     miniserie_drama]
  end

  it 'deberia sugerir solo dramas si está lloviendo' do
    sugerencias = SugerenciaDistender.sugerir(catalogo, [], true)
    expect(sugerencias).to contain_exactly(peli_drama1, peli_drama2, peli_drama3)
  end

  it 'no deberia sugerir nada si está lloviendo y no hay dramas' do
    catalogo_sin_dramas = [peli_comedia]
    sugerencias = SugerenciaDistender.sugerir(catalogo_sin_dramas, [], true)
    expect(sugerencias).to be_empty
  end

  it 'deberia sugerir de otros géneros si no está lloviendo' do
    sugerencias = SugerenciaDistender.sugerir(catalogo, [], false)
    expect(sugerencias).to contain_exactly(peli_comedia, peli_terror, peli_accion)
  end

  it 'no deberia sugerir nada si no está lloviendo y solo hay dramas' do
    catalogo_solo_dramas = [peli_drama1, peli_drama2]
    sugerencias = SugerenciaDistender.sugerir(catalogo_solo_dramas, [], false)
    expect(sugerencias).to be_empty
  end

  it 'deberia sugerir 3 peliculas si hay suficientes peliculas disponibles' do
    catalogo = [peli_drama1, peli_drama2, peli_drama3, serie_drama]

    sugerencias = SugerenciaDistender.sugerir(catalogo, [], true)

    expect(sugerencias).to contain_exactly(peli_drama1, peli_drama2, peli_drama3)
  end

  it 'deberia completar con series si faltan peliculas' do
    catalogo = [peli_drama1, peli_drama3, serie_drama]

    sugerencias = SugerenciaDistender.sugerir(catalogo, [], true)

    expect(sugerencias).to contain_exactly(peli_drama1, peli_drama3, serie_drama)
  end

  it 'deberia completar con miniseries si faltan peliculas y series' do
    catalogo = [peli_drama1, serie_drama, miniserie_drama]

    sugerencias = SugerenciaDistender.sugerir(catalogo, [], true)

    expect(sugerencias).to contain_exactly(peli_drama1, serie_drama, miniserie_drama)
  end

  it 'deberia sugerir todos los contenidos si hay menos de 3 disponibles' do
    catalogo = [peli_drama1, serie_drama]

    sugerencias = SugerenciaDistender.sugerir(catalogo, [], true)

    expect(sugerencias).to contain_exactly(peli_drama1, serie_drama)
  end

  it 'deberia sugerir combinaciones variadas cuando hay mas de 3 peliculas disponibles' do
    peliculas = (1..5).map do |i|
      Pelicula.new("PELI00#{i}", "Drama #{i}", 'Drama', 2000 + i, Date.new(2020, 1, 1))
    end

    combinaciones = Array.new(10) do
      SugerenciaDistender.sugerir(peliculas, [], true).map(&:identificador).sort
    end

    expect(combinaciones).to all(have_attributes(size: 3))
    expect(combinaciones.uniq.size).to be > 1
  end

  it 'no deberia sugerir peliculas que el usuario ya vio' do
    catalogo = [peli_drama1, peli_drama2, peli_drama3]
    vistos = [peli_drama1]

    sugerencias = SugerenciaDistender.sugerir(catalogo, vistos, true)

    expect(sugerencias).to contain_exactly(peli_drama2, peli_drama3)
  end

  it 'no deberia sugerir series que el usuario ya vio' do
    catalogo = [peli_drama1, serie_drama]
    vistos = [serie_drama]

    sugerencias = SugerenciaDistender.sugerir(catalogo, vistos, true)

    expect(sugerencias).to contain_exactly(peli_drama1)
  end

  it 'no deberia sugerir miniseries que el usuario ya vio' do
    catalogo = [peli_drama1, miniserie_drama]
    vistos = [miniserie_drama]

    sugerencias = SugerenciaDistender.sugerir(catalogo, vistos, true)

    expect(sugerencias).to contain_exactly(peli_drama1)
  end

  it 'no deberia sugerir nada si el usuario ya vio todos los contenidos disponibles' do
    catalogo = [peli_drama1, peli_drama2]
    vistos = [peli_drama1, peli_drama2]

    sugerencias = SugerenciaDistender.sugerir(catalogo, vistos, true)

    expect(sugerencias).to be_empty
  end
end
